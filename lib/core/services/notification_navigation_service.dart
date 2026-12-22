import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wrattel/core/cache/shared_pref.dart';
import 'package:wrattel/core/cache/shared_pref_keys.dart';
import 'package:wrattel/core/di/dependency_injection.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/features/layout/ui/layout_screen.dart';
import 'package:wrattel/features/notifications/logic/notifications_cubit.dart';
import 'package:wrattel/features/quran_recitation/logic/quran_recitation_cubit.dart';

/// Handles routing when a user taps a push, local, or in-app notification.
class NotificationNavigationService {
  NotificationNavigationService._();

  static Map<String, dynamic>? _pendingData;
  static bool _isLayoutReady = false;

  /// Marks that [LayoutScreen] is mounted and ready to handle deep links.
  static void markLayoutReady() {
    _isLayoutReady = true;
    consumePendingNotification();
  }

  /// Marks that [LayoutScreen] is no longer active (e.g. on logout).
  static void resetLayoutReady() {
    _isLayoutReady = false;
  }

  /// Stores notification data received while the app was terminated until
  /// [LayoutScreen] finishes mounting.
  static void setPendingNotificationData(Map<String, dynamic> data) {
    if (data.isEmpty) return;
    _pendingData = Map<String, dynamic>.from(data);
    if (_isLayoutReady) {
      consumePendingNotification();
    }
  }

  /// Consumes and navigates to any pending notification from cold start.
  static Future<void> consumePendingNotification() async {
    final data = _pendingData;
    if (data == null) return;
    _pendingData = null;
    await handleNotificationData(data);
  }

  /// Parses a string payload (either JSON map or route path) and routes.
  static Future<void> handlePayloadString(String? payload) async {
    if (payload == null || payload.trim().isEmpty) {
      await handleNotificationData(const <String, dynamic>{});
      return;
    }

    final trimmed = payload.trim();
    if (trimmed.startsWith('{')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map) {
          await handleNotificationData(Map<String, dynamic>.from(decoded));
          return;
        }
      } catch (e) {
        debugPrint('⚠️ NotificationNavigationService JSON parse error: $e');
      }
    }

    if (trimmed.startsWith('/')) {
      RoutesName.navigatorKey.currentState?.pushNamed(trimmed);
      return;
    }

    if (trimmed.startsWith('http://') ||
        trimmed.startsWith('https://') ||
        trimmed.startsWith('wartil://')) {
      await _handleActionUrl(trimmed);
      return;
    }

    await handleNotificationData({'notification_id': trimmed});
  }

  /// Routes based on `data['type']` and `data['action_url']` per backend spec.
  static Future<void> handleNotificationData(Map<String, dynamic> data) async {
    try {
      final authToken = await SharedPrefHelper.getSecuredString(
        key: SharedPrefKeys.token,
      );
      if (authToken.isEmpty) {
        debugPrint('ℹ️ Notification tap ignored: user not authenticated');
        return;
      }

      if (!_isLayoutReady || RoutesName.navigatorKey.currentState == null) {
        _pendingData = Map<String, dynamic>.from(data);
        return;
      }

      final notificationId =
          (data['notification_id'] ?? data['id'])?.toString().trim() ?? '';
      if (notificationId.isNotEmpty) {
        // Best-effort mark as read without blocking navigation
        getIt<NotificationsCubit>().markAsRead(notificationId);
      }

      final type = data['type']?.toString().trim().toLowerCase() ?? '';
      final actionUrl = data['action_url']?.toString().trim() ?? '';
      final targetId = data['target_id']?.toString().trim() ?? '';
      final sessionIdStr =
          (data['session_id'] ?? targetId).toString().trim();

      switch (type) {
        case 'admin_broadcast':
          if (actionUrl.isNotEmpty) {
            final handled = await _handleActionUrl(actionUrl);
            if (handled) return;
          }
          _pushNamed(RoutesName.notificationsScreen);
          return;

        case 'gift_received':
        case 'wallet_recharged':
          _pushNamed(RoutesName.balanceScreen);
          return;

        case 'low_balance':
          if (actionUrl.isNotEmpty && actionUrl.startsWith('wartil://')) {
            final handled = await _handleActionUrl(actionUrl);
            if (handled) return;
          }
          _pushNamed(RoutesName.packagesScreen);
          return;

        case 'booking_confirmed':
        case 'booking_cancelled':
        case 'booking_reminder':
          _pushNamed(RoutesName.bookingHistoryScreen);
          return;

        case 'maqraa_reminder':
          _switchToLayoutTab(3);
          return;

        case 'maqraa_started':
          _switchToLayoutTab(3);
          final sessionId = int.tryParse(sessionIdStr);
          if (sessionId != null && sessionId > 0) {
            getIt<QuranRecitationCubit>().joinSession(sessionId);
          }
          return;

        default:
          if (actionUrl.isNotEmpty) {
            final handled = await _handleActionUrl(actionUrl);
            if (handled) return;
          }
          _pushNamed(RoutesName.notificationsScreen);
          return;
      }
    } catch (e) {
      debugPrint('⚠️ NotificationNavigationService.handleNotificationData error: $e');
    }
  }

  static void _pushNamed(String routeName, {Object? arguments}) {
    RoutesName.navigatorKey.currentState?.pushNamed(
      routeName,
      arguments: arguments,
    );
  }

  static void _switchToLayoutTab(int index) {
    RoutesName.navigatorKey.currentState?.popUntil((route) => route.isFirst);
    LayoutScreen.selectTab(index);
  }

  static Future<bool> _handleActionUrl(String url) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return false;

    final uri = Uri.tryParse(trimmed);
    if (uri == null) return false;

    if (uri.scheme == 'http' || uri.scheme == 'https') {
      if (await canLaunchUrl(uri)) {
        return launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return false;
    }

    if (uri.scheme == 'wartil') {
      final target = '${uri.host}${uri.path}'.toLowerCase();
      if (target.contains('packages')) {
        _pushNamed(RoutesName.packagesScreen);
        return true;
      }
      if (target.contains('wallet') || target.contains('balance')) {
        _pushNamed(RoutesName.balanceScreen);
        return true;
      }
      if (target.contains('booking')) {
        _pushNamed(RoutesName.bookingHistoryScreen);
        return true;
      }
      if (target.contains('maqraa') || target.contains('session')) {
        _switchToLayoutTab(3);
        if (uri.pathSegments.isNotEmpty) {
          final maybeId = int.tryParse(uri.pathSegments.last);
          if (maybeId != null && maybeId > 0) {
            getIt<QuranRecitationCubit>().joinSession(maybeId);
          }
        }
        return true;
      }
      if (target.contains('notification')) {
        _pushNamed(RoutesName.notificationsScreen);
        return true;
      }
    }

    return false;
  }
}
