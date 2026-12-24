import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:wrattel/core/cache/shared_pref.dart';
import 'package:wrattel/core/cache/shared_pref_keys.dart';
import 'package:wrattel/core/di/dependency_injection.dart';
import 'package:wrattel/core/models/app_version_response.dart';
import 'package:wrattel/core/networking/api_services.dart';
import 'package:wrattel/core/networking/internet_connection_service.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/core/widgets/app_update_dialog.dart';

class AppUpdatePrompt {
  final AppVersionData data;
  final String? fallbackMessage;

  const AppUpdatePrompt({
    required this.data,
    this.fallbackMessage,
  });
}

/// Checks app version against the backend `/v1/app-version` endpoint and
/// coordinates optional / forced (`HTTP 426`) update prompts.
class AppVersionService {
  AppVersionService._();

  static final AppVersionService instance = AppVersionService._();

  static const Duration _checkCooldown = Duration(minutes: 2);
  static const Duration _optionalUpdateCooldown = Duration(hours: 24);

  /// Active force-update prompt observed by [ForceUpdateOverlay] above [Navigator].
  final ValueNotifier<AppUpdatePrompt?> forceUpdateNotifier =
      ValueNotifier<AppUpdatePrompt?>(null);

  String _currentVersion = '';
  int _currentBuildNumber = 0;
  bool _isInitialized = false;

  bool _isChecking = false;
  DateTime? _lastSuccessfulCheckTime;

  bool _isOptionalDialogVisible = false;
  int? _dismissedOptionalBuild;
  StreamSubscription<bool>? _connectivitySub;

  String get currentVersion => _currentVersion;
  int get currentBuildNumber => _currentBuildNumber;
  String get currentBuildString =>
      _currentBuildNumber > 0 ? '$_currentBuildNumber' : '';
  String get platform => Platform.isIOS ? 'ios' : 'android';
  String get appType => 'student';
  bool get isForceUpdateActive => forceUpdateNotifier.value != null;

  /// Loads and caches app version & build number from the native bundle.
  Future<void> init() async {
    if (_isInitialized && _currentBuildNumber > 0) return;
    try {
      final info = await PackageInfo.fromPlatform();
      _currentVersion = info.version.trim();
      _currentBuildNumber = int.tryParse(info.buildNumber.trim()) ?? 0;
      _isInitialized = true;
      debugPrint(
        '📦 AppVersionService: version=$_currentVersion, build=$_currentBuildNumber',
      );
    } catch (e) {
      debugPrint('⚠️ AppVersionService.init error: $e');
    }
  }

  /// Listens for internet restoration so missed startup checks run automatically.
  void startConnectivityListener() {
    _connectivitySub ??= InternetConnectionService().connectionChange.listen(
      (isConnected) {
        if (isConnected) {
          checkForUpdate();
        }
      },
    );
  }

  Future<void> disposeConnectivityListener() async {
    await _connectivitySub?.cancel();
    _connectivitySub = null;
  }

  /// Calls `GET /api/v1/app-version` (public endpoint) and displays an update
  /// prompt if a forced or optional update is required/available.
  Future<void> checkForUpdate({bool forceCheck = false}) async {
    if (_isChecking) return;

    if (!forceCheck && _lastSuccessfulCheckTime != null) {
      final sinceLast = DateTime.now().difference(_lastSuccessfulCheckTime!);
      if (sinceLast < _checkCooldown) {
        return;
      }
    }

    _isChecking = true;
    try {
      await init();
      final response = await getIt<ApiServices>().checkAppVersion(
        appType,
        platform,
        _currentBuildNumber,
        _currentVersion,
      );
      _lastSuccessfulCheckTime = DateTime.now();

      final data = response.data;
      if (!response.status || data == null) return;

      final bool isForce = data.forceUpdate ||
          (data.minBuildNumber != null &&
              data.minBuildNumber! > 0 &&
              _currentBuildNumber > 0 &&
              _currentBuildNumber < data.minBuildNumber!);

      final bool isUpdateAvailable = data.updateAvailable ||
          (data.latestBuildNumber != null &&
              data.latestBuildNumber! > 0 &&
              _currentBuildNumber > 0 &&
              _currentBuildNumber < data.latestBuildNumber!);

      if (isForce) {
        _activateForceUpdate(
          AppUpdatePrompt(data: data, fallbackMessage: response.message),
        );
        return;
      }

      // If admin lifted a forced block from dashboard, unblock cleanly.
      if (isForceUpdateActive) {
        forceUpdateNotifier.value = null;
      }

      if (isUpdateAvailable && !_shouldSuppressOptionalUpdate(data)) {
        _presentOptionalDialog(
          data,
          fallbackMessage: response.message,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 426) {
        handleUpgradeRequired(e.response?.data);
        return;
      }
      debugPrint('⚠️ AppVersionService.checkForUpdate DioException: $e');
    } catch (e) {
      debugPrint('⚠️ AppVersionService.checkForUpdate error: $e');
    } finally {
      _isChecking = false;
    }
  }

  /// Triggered automatically by Dio when any API responds with `HTTP 426`.
  void handleUpgradeRequired(dynamic rawBody) {
    AppVersionData data;
    String? fallbackMessage;

    if (rawBody is Map) {
      final map = Map<String, dynamic>.from(rawBody);
      fallbackMessage = map['message']?.toString();
      if (map['data'] is Map) {
        data = AppVersionData.fromJson(
          Map<String, dynamic>.from(map['data'] as Map),
        );
      } else {
        data = AppVersionData(
          appType: appType,
          platform: platform,
          forceUpdate: true,
          updateAvailable: true,
          messageAr: fallbackMessage,
        );
      }
    } else {
      data = AppVersionData(
        appType: appType,
        platform: platform,
        forceUpdate: true,
        updateAvailable: true,
      );
    }

    _activateForceUpdate(
      AppUpdatePrompt(data: data, fallbackMessage: fallbackMessage),
    );
  }

  void _activateForceUpdate(AppUpdatePrompt next) {
    _dismissOptionalDialogIfOpen();

    final current = forceUpdateNotifier.value;
    if (current != null && !_shouldReplacePrompt(current, next)) {
      return;
    }
    forceUpdateNotifier.value = next;
  }

  bool _shouldReplacePrompt(AppUpdatePrompt current, AppUpdatePrompt next) {
    final curStore = current.data.storeUrl?.trim() ?? '';
    final nextStore = next.data.storeUrl?.trim() ?? '';
    final curVer = current.data.latestVersion?.trim() ?? '';
    final nextVer = next.data.latestVersion?.trim() ?? '';
    final curMsg = current.data.messageAr?.trim() ?? '';
    final nextMsg = next.data.messageAr?.trim() ?? '';

    return (curStore.isEmpty && nextStore.isNotEmpty) ||
        (curVer.isEmpty && nextVer.isNotEmpty) ||
        (curMsg.isEmpty && nextMsg.isNotEmpty);
  }

  void _dismissOptionalDialogIfOpen() {
    if (!_isOptionalDialogVisible) return;
    final context = RoutesName.navigatorKey.currentContext;
    if (context != null) {
      try {
        Navigator.of(context, rootNavigator: true).pop();
      } catch (_) {}
    }
    _isOptionalDialogVisible = false;
  }

  bool _shouldSuppressOptionalUpdate(AppVersionData data) {
    final targetBuild = data.latestBuildNumber;
    if (targetBuild == null || targetBuild <= 0) return false;

    if (_dismissedOptionalBuild == targetBuild) return true;

    final savedBuild = SharedPrefHelper.getData(
      key: SharedPrefKeys.optionalUpdateDismissedBuild,
    );
    final savedAtMs = SharedPrefHelper.getData(
      key: SharedPrefKeys.optionalUpdateDismissedAt,
    );

    if (savedBuild is int && savedBuild == targetBuild && savedAtMs is int) {
      final elapsed = DateTime.now().millisecondsSinceEpoch - savedAtMs;
      if (elapsed >= 0 && elapsed < _optionalUpdateCooldown.inMilliseconds) {
        _dismissedOptionalBuild = targetBuild;
        return true;
      }
    }
    return false;
  }

  Future<void> _recordOptionalUpdateDismissed(AppVersionData data) async {
    final targetBuild = data.latestBuildNumber;
    if (targetBuild == null || targetBuild <= 0) return;
    _dismissedOptionalBuild = targetBuild;
    await SharedPrefHelper.saveData(
      key: SharedPrefKeys.optionalUpdateDismissedBuild,
      value: targetBuild,
    );
    await SharedPrefHelper.saveData(
      key: SharedPrefKeys.optionalUpdateDismissedAt,
      value: DateTime.now().millisecondsSinceEpoch,
    );
  }

  void _presentOptionalDialog(
    AppVersionData data, {
    String? fallbackMessage,
  }) {
    if (isForceUpdateActive || _isOptionalDialogVisible) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isForceUpdateActive || _isOptionalDialogVisible) return;
      final context = RoutesName.navigatorKey.currentContext;
      if (context == null) return;

      _isOptionalDialogVisible = true;

      showDialog<void>(
        context: context,
        barrierDismissible: true,
        useRootNavigator: true,
        builder: (_) => AppUpdateDialog(
          data: data,
          isForce: false,
          fallbackMessage: fallbackMessage,
          onLaterPressed: () {
            unawaited(_recordOptionalUpdateDismissed(data));
          },
        ),
      ).whenComplete(() {
        _isOptionalDialogVisible = false;
      });
    });
  }
}
