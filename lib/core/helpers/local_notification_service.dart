import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:wrattel/core/services/notification_navigation_service.dart';

/// [LocalNotificationService]
///
/// Singleton service for managing Android Notification Channels and displaying
/// heads-up notifications (including Rich Push images) across FCM and Pusher.
class LocalNotificationService {
  LocalNotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  // ─── 5 Android Channels (exact IDs required by backend) ────────────────────
  static const String channelGeneral = 'wartil_general';
  static const String channelBookings = 'wartil_bookings';
  static const String channelMaqraa = 'wartil_maqraa';
  static const String channelFinance = 'wartil_finance';
  static const String channelCalls = 'wartil_calls';

  static const Map<String, ({String name, String desc, Importance importance})>
      _channels = {
    channelGeneral: (
      name: 'الإشعارات العامة',
      desc: 'الإشعارات العامة وإعلانات الإدارة',
      importance: Importance.high,
    ),
    channelBookings: (
      name: 'إشعارات الحجوزات',
      desc: 'تأكيد وإلغاء الحجوزات وتذكيرات الجلسات',
      importance: Importance.max,
    ),
    channelMaqraa: (
      name: 'إشعارات المقرأة',
      desc: 'تذكير المقرأة وإشعار بدء الحلقات',
      importance: Importance.max,
    ),
    channelFinance: (
      name: 'الرصيد والباقات',
      desc: 'الهدايا وشحن الباقات وتنبيهات الرصيد',
      importance: Importance.high,
    ),
    channelCalls: (
      name: 'المكالمات الواردة',
      desc: 'إشعارات ورنة المكالمات الواردة',
      importance: Importance.max,
    ),
  };

  /// Tracks recently displayed notification IDs to prevent duplicate banners
  /// when both Pusher and FCM deliver the same notification in foreground.
  static final Map<String, DateTime> _recentNotificationIds = {};

  static bool shouldShowAndTrack(String? notificationId) {
    if (notificationId == null || notificationId.trim().isEmpty) return true;
    final key = notificationId.trim();
    final now = DateTime.now();
    _recentNotificationIds.removeWhere(
      (_, ts) => now.difference(ts) > const Duration(seconds: 30),
    );
    if (_recentNotificationIds.containsKey(key)) {
      return false;
    }
    _recentNotificationIds[key] = now;
    return true;
  }

  /// Resolves the appropriate Android channel ID from an explicit [channelId]
  /// or notification [type].
  static String resolveChannelId({String? channelId, String? type}) {
    if (channelId != null && _channels.containsKey(channelId)) {
      return channelId;
    }
    switch (type?.toLowerCase().trim()) {
      case 'booking_confirmed':
      case 'booking_cancelled':
      case 'booking_reminder':
      case 'teacher_cancelled_slot':
        return channelBookings;
      case 'maqraa_reminder':
      case 'maqraa_started':
      case 'teacher_started_session':
      case 'session_reminder':
        return channelMaqraa;
      case 'gift_received':
      case 'wallet_recharged':
      case 'low_balance':
      case 'payment_success':
        return channelFinance;
      case 'incoming_call':
      case 'call_ended':
      case 'missed_call':
        return channelCalls;
      case 'admin_broadcast':
      case 'new_ad':
      case 'new_rating':
      case 'new_report':
      default:
        return channelGeneral;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Initialisation
  // ─────────────────────────────────────────────────────────────────────────

  /// Call once in `main` after `WidgetsFlutterBinding.ensureInitialized`.
  static Future<void> init(GlobalKey<NavigatorState> navigatorKey) async {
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

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      for (final entry in _channels.entries) {
        await androidPlugin.createNotificationChannel(
          AndroidNotificationChannel(
            entry.key,
            entry.value.name,
            description: entry.value.desc,
            importance: entry.value.importance,
            playSound: true,
            enableVibration: true,
          ),
        );
      }
    }

    // Handle cold start if app was opened by tapping a local notification
    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp == true) {
      final payload = launchDetails?.notificationResponse?.payload;
      if (payload != null && payload.isNotEmpty) {
        await NotificationNavigationService.handlePayloadString(payload);
      }
    }

    debugPrint('✅ LocalNotificationService: initialized with 5 channels');
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Public API
  // ─────────────────────────────────────────────────────────────────────────

  /// Show a heads-up notification in the system status bar.
  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    String? channelId,
    String? type,
    String? imageUrl,
    String? deduplicationId,
  }) async {
    if (!shouldShowAndTrack(deduplicationId)) {
      debugPrint('ℹ️ LocalNotificationService: skipped duplicate id=$deduplicationId');
      return;
    }

    final resolvedChannelId = resolveChannelId(channelId: channelId, type: type);
    final channelMeta = _channels[resolvedChannelId] ?? _channels[channelGeneral]!;

    StyleInformation? styleInfo;
    AndroidBitmap<Object>? largeIcon;
    if (imageUrl != null && imageUrl.trim().isNotEmpty) {
      final bytes = await _downloadImageBytes(imageUrl.trim());
      if (bytes != null) {
        final bitmap = ByteArrayAndroidBitmap(bytes);
        largeIcon = bitmap;
        styleInfo = BigPictureStyleInformation(
          bitmap,
          largeIcon: bitmap,
          contentTitle: title,
          summaryText: body,
          hideExpandedLargeIcon: false,
        );
      }
    }

    final androidDetails = AndroidNotificationDetails(
      resolvedChannelId,
      channelMeta.name,
      channelDescription: channelMeta.desc,
      importance: channelMeta.importance,
      priority: channelMeta.importance == Importance.max
          ? Priority.max
          : Priority.high,
      icon: '@mipmap/launcher_icon',
      color: const Color(0xFF1A4D2E),
      largeIcon: largeIcon,
      styleInformation: styleInfo,
      playSound: true,
      enableVibration: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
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
    debugPrint(
      '🔔 LocalNotificationService: showed "$title" (id=$id, ch=$resolvedChannelId)',
    );
  }

  static Future<Uint8List?> _downloadImageBytes(String url) async {
    try {
      final response = await Dio().get<List<int>>(
        url,
        options: Options(
          responseType: ResponseType.bytes,
          sendTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
        ),
      );
      final data = response.data;
      if (data == null || data.isEmpty) return null;
      return Uint8List.fromList(data);
    } catch (e) {
      debugPrint('⚠️ LocalNotificationService image download failed: $e');
      return null;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Private
  // ─────────────────────────────────────────────────────────────────────────

  static void _onNotificationTap(NotificationResponse response) {
    final payload = response.payload;
    debugPrint('🔔 Notification tapped: payload=$payload');
    NotificationNavigationService.handlePayloadString(payload);
  }
}
