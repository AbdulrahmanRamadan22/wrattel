import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:wrattel/core/cache/shared_pref.dart';
import 'package:wrattel/core/cache/shared_pref_keys.dart';
import 'package:wrattel/core/di/dependency_injection.dart';
import 'package:wrattel/core/helpers/local_notification_service.dart';
import 'package:wrattel/core/networking/api_services.dart';
import 'package:wrattel/core/services/notification_navigation_service.dart';
import 'package:wrattel/features/notifications/data/models/device_token_request.dart';
import 'package:wrattel/features/notifications/data/models/notifications_response.dart';
import 'package:wrattel/features/notifications/logic/notifications_cubit.dart';

/// Top-level background FCM handler required by `firebase_messaging`.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
    debugPrint(
      '📩 FCM background message: ${message.messageId}, type=${message.data['type']}',
    );
  } catch (e) {
    debugPrint('⚠️ FCM background handler error: $e');
  }
}

/// Coordinates Firebase Cloud Messaging initialization, device token registration/unregistration,
/// foreground display, and notification tap handling for the Student app.
class FcmService {
  FcmService._();

  static final FcmService instance = FcmService._();

  static const List<int> _retryDelaysSeconds = [5, 15, 30];

  bool _isInitialized = false;
  Future<void>? _registerInFlight;
  String? _lastRegisteredFcmToken;
  String? _lastRegisteredAuthToken;
  Timer? _retryTimer;
  int _retryAttempt = 0;

  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onOpenedAppSub;

  /// Initializes Firebase, registers background/foreground listeners, and
  /// checks if the app was cold-started from an FCM notification.
  Future<void> init() async {
    if (_isInitialized) return;
    _isInitialized = true;

    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      final messaging = FirebaseMessaging.instance;

      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      // On iOS, let APNs show foreground alerts natively when a notification
      // payload is present; Android uses flutter_local_notifications in onMessage.
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );

      // ignore: deprecated_member_use
      _tokenRefreshSub = messaging.onTokenRefresh.listen((newToken) {
        debugPrint('🔄 FCM token refreshed');
        registerDeviceToken(tokenOverride: newToken, force: true);
      });

      _onMessageSub = FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
      _onOpenedAppSub = FirebaseMessaging.onMessageOpenedApp.listen((message) {
        debugPrint('📩 FCM onMessageOpenedApp: ${message.data}');
        NotificationNavigationService.handleNotificationData(message.data);
      });

      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        debugPrint('📩 FCM getInitialMessage: ${initialMessage.data}');
        NotificationNavigationService.setPendingNotificationData(
          initialMessage.data,
        );
      }

      debugPrint('✅ FcmService: initialized');
    } catch (e) {
      debugPrint('⚠️ FcmService.init error: $e');
    }
  }

  /// Registers the current device FCM token with the backend if the user is authenticated.
  Future<void> registerDeviceToken({
    String? tokenOverride,
    bool force = false,
  }) async {
    while (_registerInFlight != null) {
      try {
        await _registerInFlight;
      } catch (_) {}
      if (!force && tokenOverride == null) {
        return;
      }
    }

    if (force || tokenOverride != null) {
      _cancelRetry();
    }

    _registerInFlight = _doRegisterDeviceToken(
      tokenOverride: tokenOverride,
      force: force,
    );
    try {
      await _registerInFlight;
    } finally {
      _registerInFlight = null;
    }
  }

  Future<void> _doRegisterDeviceToken({
    String? tokenOverride,
    bool force = false,
  }) async {
    try {
      final authToken = await SharedPrefHelper.getSecuredString(
        key: SharedPrefKeys.token,
      );
      if (authToken.isEmpty) {
        _cancelRetry();
        return;
      }

      final fcmToken = tokenOverride ?? await _getSafeFcmToken();
      if (fcmToken == null || fcmToken.isEmpty) {
        debugPrint('⚠️ FcmService: FCM token unavailable yet');
        _scheduleRetry(tokenOverride: tokenOverride, force: force);
        return;
      }

      if (!force &&
          _lastRegisteredFcmToken == fcmToken &&
          _lastRegisteredAuthToken == authToken) {
        _cancelRetry();
        return;
      }

      final deviceInfo = await _getDeviceMetadata();
      final locale = PlatformDispatcher.instance.locale.languageCode;
      final effectiveLocale = locale.isNotEmpty ? locale : 'ar';

      await getIt<ApiServices>().registerDevice(
        RegisterDeviceRequest(
          token: fcmToken,
          platform: Platform.isIOS ? 'ios' : 'android',
          appType: 'student',
          deviceId: deviceInfo.deviceId,
          deviceName: deviceInfo.deviceName,
          locale: effectiveLocale,
        ),
      );

      _cancelRetry();
      _lastRegisteredFcmToken = fcmToken;
      _lastRegisteredAuthToken = authToken;
      await SharedPrefHelper.saveData(
        key: SharedPrefKeys.fcmToken,
        value: fcmToken,
      );
      debugPrint('✅ FcmService: device token registered (${deviceInfo.deviceName})');
    } catch (e) {
      debugPrint('⚠️ FcmService.registerDeviceToken error: $e');
      _scheduleRetry(tokenOverride: tokenOverride, force: force);
    }
  }

  void _cancelRetry() {
    _retryTimer?.cancel();
    _retryTimer = null;
    _retryAttempt = 0;
  }

  void _scheduleRetry({String? tokenOverride, bool force = false}) {
    if (_retryAttempt >= _retryDelaysSeconds.length) return;
    final delay = Duration(seconds: _retryDelaysSeconds[_retryAttempt]);
    _retryAttempt++;
    _retryTimer?.cancel();
    _retryTimer = Timer(delay, () {
      unawaited(
        registerDeviceToken(tokenOverride: tokenOverride, force: force),
      );
    });
  }

  /// Unregisters the current FCM token from the backend before logging out.
  Future<void> unregisterDeviceToken() async {
    _cancelRetry();
    try {
      final authToken = await SharedPrefHelper.getSecuredString(
        key: SharedPrefKeys.token,
      );
      if (authToken.isEmpty) return;

      final fcmToken = _lastRegisteredFcmToken ??
          SharedPrefHelper.getData(key: SharedPrefKeys.fcmToken)?.toString() ??
          await _getSafeFcmToken();

      if (fcmToken == null || fcmToken.isEmpty) return;

      await getIt<ApiServices>()
          .unregisterDevice(UnregisterDeviceRequest(token: fcmToken))
          .timeout(const Duration(seconds: 5));

      _lastRegisteredFcmToken = null;
      _lastRegisteredAuthToken = null;
      NotificationNavigationService.resetLayoutReady();
      debugPrint('✅ FcmService: device token unregistered');
    } catch (e) {
      _lastRegisteredFcmToken = null;
      _lastRegisteredAuthToken = null;
      NotificationNavigationService.resetLayoutReady();
      debugPrint('⚠️ FcmService.unregisterDeviceToken error: $e');
    }
  }

  Future<String?> _getSafeFcmToken() async {
    try {
      if (Platform.isIOS) {
        // On iOS, APNs token may take a short moment right after app startup.
        var apnsToken = await FirebaseMessaging.instance.getAPNSToken();
        if (apnsToken == null) {
          for (var i = 0; i < 3; i++) {
            await Future<void>.delayed(const Duration(seconds: 1));
            apnsToken = await FirebaseMessaging.instance.getAPNSToken();
            if (apnsToken != null) break;
          }
        }
        if (apnsToken == null) {
          debugPrint('ℹ️ FcmService: APNs token not ready yet');
          return null;
        }
      }
      // ignore: deprecated_member_use
      return await FirebaseMessaging.instance.getToken();
    } catch (e) {
      debugPrint('⚠️ FcmService._getSafeFcmToken error: $e');
      return null;
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    debugPrint('📩 FCM onMessage: id=${message.messageId}, data=${message.data}');

    final data = message.data;
    final String? notificationId =
        (data['notification_id'] ?? data['id'])?.toString() ?? message.messageId;
    final String title =
        message.notification?.title ?? data['title']?.toString() ?? 'ورتل';
    final String body =
        message.notification?.body ??
            data['body']?.toString() ??
            data['message']?.toString() ??
            '';
    final String? type = data['type']?.toString();
    final String? channelId = data['channel_id']?.toString();
    final String? imageUrl = message.notification?.android?.imageUrl ??
        message.notification?.apple?.imageUrl ??
        data['image_url']?.toString() ??
        data['image']?.toString();

    // Update in-app notifications list and bell badge
    final authToken = await SharedPrefHelper.getSecuredString(
      key: SharedPrefKeys.token,
    );
    if (authToken.isNotEmpty) {
      final model = NotificationModel(
        id: notificationId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        message: body,
        type: type,
        channelId: channelId,
        targetId: data['target_id']?.toString(),
        actionUrl: data['action_url']?.toString(),
        imageUrl: imageUrl,
        payload: Map<String, dynamic>.from(data),
        isRead: false,
        createdAt: 'الآن',
      );
      getIt<NotificationsCubit>().addNewNotification(model);
    }

    final bool notificationsEnabled =
        SharedPrefHelper.getData(key: SharedPrefKeys.notificationsEnabled) ??
            true;
    if (!notificationsEnabled) return;

    // On iOS, foreground notification payloads are displayed natively via
    // setForegroundNotificationPresentationOptions; only display locally on Android
    // or for data-only messages.
    if (Platform.isAndroid || message.notification == null) {
      await LocalNotificationService.showNotification(
        id: (notificationId ?? DateTime.now().millisecondsSinceEpoch.toString())
            .hashCode,
        title: title,
        body: body,
        payload: jsonEncode(data),
        channelId: channelId,
        type: type,
        imageUrl: imageUrl,
        deduplicationId: notificationId,
      );
    }
  }

  Future<({String deviceId, String deviceName})> _getDeviceMetadata() async {
    final plugin = DeviceInfoPlugin();
    String? storedId =
        SharedPrefHelper.getData(key: SharedPrefKeys.deviceId)?.toString();

    if (Platform.isAndroid) {
      final info = await plugin.androidInfo;
      if (storedId == null || storedId.isEmpty) {
        storedId = _generateStableDeviceId('android');
        await SharedPrefHelper.saveData(
          key: SharedPrefKeys.deviceId,
          value: storedId,
        );
      }
      final brand = info.brand.trim();
      final model = info.model.trim();
      final deviceName = model.toLowerCase().startsWith(brand.toLowerCase())
          ? model
          : '$brand $model'.trim();
      return (
        deviceId: storedId,
        deviceName: deviceName.isNotEmpty ? deviceName : 'Android Device',
      );
    } else if (Platform.isIOS) {
      final info = await plugin.iosInfo;
      final vendorId = info.identifierForVendor;
      if (vendorId != null && vendorId.isNotEmpty) {
        storedId = vendorId;
        await SharedPrefHelper.saveData(
          key: SharedPrefKeys.deviceId,
          value: storedId,
        );
      } else if (storedId == null || storedId.isEmpty) {
        storedId = _generateStableDeviceId('ios');
        await SharedPrefHelper.saveData(
          key: SharedPrefKeys.deviceId,
          value: storedId,
        );
      }
      final name = info.modelName.isNotEmpty ? info.modelName : info.name;
      return (
        deviceId: storedId,
        deviceName: name.isNotEmpty ? name : 'iOS Device',
      );
    }

    storedId ??= _generateStableDeviceId('device');
    return (deviceId: storedId, deviceName: 'Mobile Device');
  }

  String _generateStableDeviceId(String prefix) {
    final rng = Random.secure();
    final bytes = List<int>.generate(12, (_) => rng.nextInt(256));
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '$prefix-$hex';
  }

  Future<void> dispose() async {
    _cancelRetry();
    await _tokenRefreshSub?.cancel();
    await _onMessageSub?.cancel();
    await _onOpenedAppSub?.cancel();
  }
}
