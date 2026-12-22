import 'dart:io';

import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:wrattel/core/di/dependency_injection.dart';
import 'package:wrattel/core/models/app_version_response.dart';
import 'package:wrattel/core/networking/api_services.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/core/widgets/app_update_dialog.dart';

/// Checks app version against the backend `/v1/app-version` endpoint and
/// coordinates optional / forced (`HTTP 426`) update prompts.
class AppVersionService {
  AppVersionService._();

  static final AppVersionService instance = AppVersionService._();

  String _currentVersion = '';
  int _currentBuildNumber = 0;
  bool _isInitialized = false;

  bool _isChecking = false;
  DateTime? _lastCheckTime;

  bool _isDialogVisible = false;
  bool _isShowingForceDialog = false;
  int? _dismissedOptionalBuild;

  AppVersionData? _pendingForceData;
  String? _pendingFallbackMessage;

  String get currentVersion => _currentVersion;
  int get currentBuildNumber => _currentBuildNumber;
  String get currentBuildString =>
      _currentBuildNumber > 0 ? '$_currentBuildNumber' : '';
  String get platform => Platform.isIOS ? 'ios' : 'android';
  String get appType => 'student';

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

  /// Calls `GET /api/v1/app-version` (public endpoint) and displays an update
  /// dialog if a forced or optional update is required/available.
  Future<void> checkForUpdate({bool forceCheck = false}) async {
    if (_isChecking || _isShowingForceDialog) return;

    if (!forceCheck && _lastCheckTime != null) {
      final sinceLast = DateTime.now().difference(_lastCheckTime!);
      if (sinceLast < const Duration(minutes: 2)) {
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
      _lastCheckTime = DateTime.now();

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
        _presentDialog(
          data,
          isForce: true,
          fallbackMessage: response.message,
        );
      } else if (isUpdateAvailable) {
        final targetBuild = data.latestBuildNumber;
        if (targetBuild != null && _dismissedOptionalBuild == targetBuild) {
          return;
        }
        _presentDialog(
          data,
          isForce: false,
          fallbackMessage: response.message,
        );
      }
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

    _presentDialog(
      data,
      isForce: true,
      fallbackMessage: fallbackMessage,
    );
  }

  /// Shows any queued force-update prompt if the navigator was not ready yet.
  void consumePendingForceUpdate() {
    final pending = _pendingForceData;
    if (pending == null) return;
    final msg = _pendingFallbackMessage;
    _pendingForceData = null;
    _pendingFallbackMessage = null;
    _presentDialog(pending, isForce: true, fallbackMessage: msg);
  }

  void _presentDialog(
    AppVersionData data, {
    required bool isForce,
    String? fallbackMessage,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = RoutesName.navigatorKey.currentContext;
      if (context == null) {
        if (isForce) {
          _pendingForceData = data;
          _pendingFallbackMessage = fallbackMessage;
        }
        return;
      }

      if (_isDialogVisible) {
        if (_isShowingForceDialog || !isForce) {
          return;
        }
        // Upgrade an already-open optional dialog to a forced one
        try {
          Navigator.of(context, rootNavigator: true).pop();
        } catch (_) {}
        _isDialogVisible = false;
      }

      _isDialogVisible = true;
      _isShowingForceDialog = isForce;

      showDialog<void>(
        context: context,
        barrierDismissible: !isForce,
        useRootNavigator: true,
        builder: (_) => AppUpdateDialog(
          data: data,
          isForce: isForce,
          fallbackMessage: fallbackMessage,
          onLaterPressed: () {
            _dismissedOptionalBuild = data.latestBuildNumber;
          },
        ),
      ).whenComplete(() {
        _isDialogVisible = false;
        _isShowingForceDialog = false;
      });
    });
  }
}
