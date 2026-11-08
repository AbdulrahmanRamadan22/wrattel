import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// [LocalNotificationService]
///
/// Singleton service for displaying system status-bar notifications
/// (Heads-up banners) without FCM.
///
/// Usage:
/// ```dart
/// await LocalNotificationService.init(navigatorKey);
/// LocalNotificationService.showNotification(id: 1, title: 'New', body: 'msg');
/// ```
class LocalNotificationService {
  LocalNotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static GlobalKey<NavigatorState>? _navigatorKey;

  // ─── Android channel constants ─────────────────────────────────────────────
  static const String _channelId   = 'wrattel_high_importance';
  static const String _channelName = 'إشعارات وراتل';
  static const String _channelDesc = 'إشعارات المكالمات والجلسات والإشعارات العامة';

  // ─────────────────────────────────────────────────────────────────────────
  // Initialisation
  // ─────────────────────────────────────────────────────────────────────────

  /// Call once in [main] after [WidgetsFlutterBinding.ensureInitialized].
  static Future<void> init(GlobalKey<NavigatorState> navigatorKey) async {
    _navigatorKey = navigatorKey;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/launcher_icon');

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // Create the high-importance Android channel once
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            _channelId,
            _channelName,
            description: _channelDesc,
            importance: Importance.max,
            playSound: true,
            enableVibration: true,
          ),
        );

    debugPrint('✅ LocalNotificationService: initialized');
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Public API
  // ─────────────────────────────────────────────────────────────────────────

  /// Show a heads-up notification in the system status bar.
  ///
  /// [payload] is an optional route string to navigate to on tap.
  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDesc,
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/launcher_icon',
      playSound: true,
      enableVibration: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: details,
      payload: payload,
    );
    debugPrint('🔔 LocalNotificationService: showed "$title" (id=$id)');
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Private
  // ─────────────────────────────────────────────────────────────────────────

  static void _onNotificationTap(NotificationResponse response) {
    final payload = response.payload;
    debugPrint('🔔 Notification tapped: payload=$payload');

    if (payload != null && payload.isNotEmpty) {
      _navigatorKey?.currentState?.pushNamed(payload);
    }
  }
}
