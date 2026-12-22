import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:wrattel/core/helpers/local_notification_service.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/core/services/call_keepalive_service.dart';
import 'package:wrattel/core/di/dependency_injection.dart';
import 'package:wrattel/features/notifications/logic/notifications_cubit.dart';
import 'package:wrattel/features/notifications/data/models/notifications_response.dart';
import 'package:wrattel/core/config/env_config.dart';
import 'package:wrattel/core/networking/pusher_service.dart';

/// [CallService]
///
/// Central orchestrator for the Real-Time Push & Calls system.
///
/// Responsibilities:
/// 1. Initialises Pusher WebSocket connection.
/// 2. Starts the Android Foreground Service (KeepAlive) on connection.
/// 3. Handles incoming call events → shows CallKit UI.
/// 4. Handles call end/cancel/reject events → dismisses CallKit UI.
/// 5. Handles incoming notifications → updates Cubit + shows system banner.
/// 6. Listens to CallKit user actions (accept/decline/timeout).
class CallService {
  CallService._();

  static final CallService instance = CallService._();

  final PusherService _pusherService = PusherService();
  StreamSubscription? _callKitSubscription;

  /// Callback invoked when the peer ends/rejects the call while the
  /// voice-session screen is open — the screen can subscribe to this
  /// to close itself cleanly.
  void Function(String callId, [String status])? onCallEndedByPeer;

  // ─────────────────────────────────────────────────────────────────────────
  // Public API
  // ─────────────────────────────────────────────────────────────────────────

  /// Initialise Pusher and start listening for all real-time events.
  /// Call this once after the user logs in (e.g. in [LayoutScreen]).
  Future<void> init(int userId) async {
    await _initPusher(userId);
    _listenToCallKitEvents();
  }

  /// Dispose subscriptions and stop the foreground service.
  /// Call on logout.
  Future<void> dispose() async {
    await _callKitSubscription?.cancel();
    _callKitSubscription = null;
    await FlutterCallkitIncoming.endAllCalls();
    await CallKeepaliveService.stop();
    _pusherService.disconnect();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Pusher
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> _initPusher(int userId) async {
    await _pusherService.initPusher(
      apiKey: EnvConfig.pusherKey,
      cluster: EnvConfig.pusherCluster,
      // ── Called once WebSocket handshake succeeds ───────────────────────
      onConnected: () {
        debugPrint('✅ CallService: Pusher connected – starting keepalive');
        CallKeepaliveService.start();
      },
      onEvent: _onPusherEvent,
    );

    // Subscribe to channels
    _pusherService.subscribeToChannel(EnvConfig.pusherTeacherStatusChannel);
    if (userId != 0) {
      _pusherService.subscribeToChannel('private-App.Models.User.$userId');
      _pusherService.subscribeToChannel('private-student.$userId');
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Pusher event handler
  // ─────────────────────────────────────────────────────────────────────────

  void _onPusherEvent(String channel, String event, dynamic data) {
    debugPrint('📡 Pusher event [$channel] $event');

    final clean = event.toLowerCase().replaceAll('.', '').replaceAll('_', '').replaceAll('-', '');

    if (clean.contains('incomingcall') || (clean.contains('call') && clean.contains('incoming'))) {
      _handleIncomingCall(data);
    } else if (clean.contains('callstatusupdated') ||
               clean.contains('updatedstatuscall') ||
               clean.contains('callrejected') ||
               clean.contains('callended')) {
      _handleCallEnded(data);
    } else if (clean.contains('notification')) {
      _handleNotification(data);
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Incoming call
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> _handleIncomingCall(dynamic data) async {
    try {
      final dynamic rawCallId = (data is Map) ? data['call_id'] : null;
      final callId     = rawCallId?.toString() ?? 'call_${DateTime.now().millisecondsSinceEpoch}';
      final callerName = (data is Map ? data['caller_name'] : null)?.toString() ?? 'مكالمة واردة';
      final avatar     = (data is Map ? data['avatar'] : null) as String?;

      final params = CallKitParams(
        id: callId,
        nameCaller: callerName,
        appName: 'ورتل',
        avatar: avatar,
        type: 0, // 0 = audio, 1 = video
        duration: 30000, // 30 seconds ring timeout
        android: AndroidParams(
          isCustomNotification: true,
          isShowLogo: false,
          ringtonePath: 'system_ringtone_default',
          backgroundColor: '#024F57',
          actionColor: '#4CAF50',
          textAccept: 'قبول',
          textDecline: 'رفض',
        ),
        ios: const IOSParams(
          iconName: 'CallKitLogo',
          handleType: 'generic',
          supportsVideo: false,
          maximumCallsPerCallGroup: 1,
          audioSessionMode: 'default',
          audioSessionActive: true,
          configureAudioSession: true,
          supportsDTMF: true,
          supportsHolding: false,
          supportsGrouping: false,
          supportsUngrouping: false,
        ),
        extra: data is Map<String, dynamic> ? data : null,
      );

      await FlutterCallkitIncoming.showCallkitIncoming(params);
      debugPrint('📞 CallService: Showing incoming call UI for $callerName (id=$callId)');
    } catch (e) {
      debugPrint('⚠️ CallService._handleIncomingCall error: $e');
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Call ended by peer
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> _handleCallEnded(dynamic data) async {
    try {
      dynamic parsed = data;
      if (data is String) {
        try {
          parsed = jsonDecode(data);
        } catch (_) {}
      }
      final callId = (parsed is Map
          ? (parsed['call_id'] ?? parsed['callId'] ?? parsed['id'] ?? '')
          : '').toString();
      final status = (parsed is Map ? (parsed['status'] ?? '') : '').toString().toLowerCase().trim();

      // إنهاء المكالمة المحددة فقط وتفادي endAllCalls غير الضروري
      if (callId.isNotEmpty) {
        try {
          await FlutterCallkitIncoming.endCall(callId);
        } catch (_) {}
      }
      debugPrint('📞 CallService: Call ended by peer (id=$callId, status=$status)');
      if (callId.isNotEmpty) {
        onCallEndedByPeer?.call(callId, status);
      }
    } catch (e) {
      debugPrint('⚠️ CallService._handleCallEnded error: $e');
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Notification from server
  // ─────────────────────────────────────────────────────────────────────────

  void _handleNotification(dynamic data) {
    try {
      final notificationData = data['notification'];
      if (notificationData == null) return;

      final notification = NotificationModel.fromJson(
        notificationData as Map<String, dynamic>,
      );

      // 1. Update in-memory list and unread badge in the Cubit
      getIt<NotificationsCubit>().addNewNotification(notification);

      // 2. Show system status-bar banner
      LocalNotificationService.showNotification(
        id: notification.id.hashCode,
        title: notification.title ?? 'ورتل',
        body: notification.message ?? '',
        payload: jsonEncode(notification.toDeepLinkData()),
        channelId: notification.channelId,
        type: notification.type,
        imageUrl: notification.imageUrl,
        deduplicationId: notification.id,
      );
    } catch (e) {
      debugPrint('⚠️ CallService._handleNotification error: $e');
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // CallKit user-action listener
  // ─────────────────────────────────────────────────────────────────────────

  void _listenToCallKitEvents() {
    _callKitSubscription = FlutterCallkitIncoming.onEvent.listen(
      (event) async {
        if (event == null) return;
        debugPrint('📞 CallKit event: ${event.eventName}');

        if (event is CallEventActionCallAccept) {
          // User accepted → navigate to the voice session screen
          final callId = event.callKitParams.id;
          debugPrint('✅ Call accepted: $callId');
          RoutesName.navigatorKey.currentState?.pushNamed(
            RoutesName.voiceSessionScreen,
            arguments: {'callId': callId},
          );
        } else if (event is CallEventActionCallDecline) {
          final callId = event.callKitParams.id;
          debugPrint('❌ Call declined: $callId');
          await FlutterCallkitIncoming.endAllCalls();
        } else if (event is CallEventActionCallTimeout) {
          debugPrint('⏰ Call timed out: ${event.id}');
          await FlutterCallkitIncoming.endAllCalls();
        } else if (event is CallEventActionCallEnded) {
          debugPrint('📞 Call ended: ${event.callKitParams.id}');
        }
      },
      onError: (error) {
        debugPrint('⚠️ CallKit event error: $error');
      },
    );
  }
}
