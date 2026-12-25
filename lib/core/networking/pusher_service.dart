import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:wrattel/core/cache/shared_pref.dart';
import 'package:wrattel/core/cache/shared_pref_keys.dart';
import 'package:wrattel/core/config/env_config.dart';
import 'package:wrattel/core/services/call_keepalive_service.dart';

/// [PusherService]
///
/// Singleton wrapper around [PusherChannelsFlutter].
/// Guarantees a single Pusher client/connection per app session, supports
/// disconnecting in background and reconnecting on foreground resume,
/// and tracks active channel subscriptions.
class PusherService {
  late final PusherChannelsFlutter pusher;

  static final PusherService _instance = PusherService._internal();
  factory PusherService() => _instance;
  PusherService._internal() {
    pusher = PusherChannelsFlutter.getInstance();
  }

  /// Optional callback fired once after a successful Pusher connection.
  void Function()? onConnected;

  final List<Function(String channelName, String eventName, dynamic data)>
      _eventHandlers = [];

  /// Channels currently desired by the active session (preserved across
  /// background disconnect/resume cycles, cleared on full [disconnect]).
  final Set<String> _desiredChannels = {};

  /// Channels actually subscribed on the underlying Pusher client right now.
  final Set<String> _subscribedChannels = {};

  bool _isInitialized = false;
  Future<void>? _initInFlight;
  bool _isConnected = false;
  bool _isPausedInBackground = false;

  void addEventHandler(
    Function(String channelName, String eventName, dynamic data) handler,
  ) {
    if (!_eventHandlers.contains(handler)) {
      _eventHandlers.add(handler);
    }
  }

  void removeEventHandler(
    Function(String channelName, String eventName, dynamic data) handler,
  ) {
    _eventHandlers.remove(handler);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Public API
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> initPusher({
    required String apiKey,
    required String cluster,
    required Function(String channelName, String eventName, dynamic data)
        onEvent,
    void Function()? onConnected,
  }) async {
    if (onConnected != null) {
      this.onConnected = onConnected;
    }
    addEventHandler(onEvent);

    if (_isInitialized) {
      if (!_isConnected && !_isPausedInBackground) {
        await reconnect();
      }
      return;
    }

    if (_initInFlight != null) {
      return _initInFlight!;
    }

    _initInFlight = _doInit(apiKey: apiKey, cluster: cluster);
    try {
      await _initInFlight;
    } finally {
      _initInFlight = null;
    }
  }

  Future<void> _doInit({
    required String apiKey,
    required String cluster,
  }) async {
    try {
      await pusher.init(
        apiKey: apiKey,
        cluster: cluster,
        useTLS: true,
        onConnectionStateChange: (currentState, previousState) {
          debugPrint('Pusher state: $previousState → $currentState');
          _isConnected = currentState == 'CONNECTED';
          if (_isConnected) {
            onConnected?.call();
            unawaited(_resubscribeDesiredChannels());
          }
        },
        onError: (message, code, error) {
          debugPrint('Pusher error: $message (code=$code)');
        },
        onEvent: (event) {
          for (final handler in List.from(_eventHandlers)) {
            try {
              handler(event.channelName, event.eventName, event.data);
            } catch (e) {
              debugPrint('Pusher handler error: $e');
            }
          }
        },
        onAuthorizer: (channelName, socketId, options) async {
          final token = await SharedPrefHelper.getSecuredString(
            key: SharedPrefKeys.token,
          );
          if (token.isEmpty) {
            debugPrint('⚠️ Pusher Auth skipped on [$channelName]: empty token');
            return null;
          }

          try {
            final dio = Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ),
            );
            final response = await dio.post(
              '${EnvConfig.apiBaseUrl}broadcasting/auth',
              data: {
                'socket_id': socketId,
                'channel_name': channelName,
              },
              options: Options(
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                  'Authorization': 'Bearer $token',
                },
              ),
            );
            debugPrint(
              '🔑 Pusher Auth Success for [$channelName] -> status: ${response.statusCode}',
            );
            final data = response.data;
            if (data is Map &&
                data['auth'] is String &&
                (data['auth'] as String).isNotEmpty) {
              // SwiftPusherChannelsFlutterPlugin casts result to [String: String] and force-unwraps auth!
              final result = <String, String>{
                'auth': data['auth'] as String,
              };
              if (data['channel_data'] != null) {
                result['channel_data'] = data['channel_data'].toString();
              }
              if (data['shared_secret'] != null) {
                result['shared_secret'] = data['shared_secret'].toString();
              }
              return result;
            }
            debugPrint(
              '⚠️ Pusher Auth invalid payload on [$channelName]: $data',
            );
            return null;
          } catch (e) {
            debugPrint('⚠️ Pusher Auth Error on [$channelName]: $e');
            return null;
          }
        },
      );

      _isInitialized = true;
      if (!_isPausedInBackground) {
        await pusher.connect();
      }
    } catch (e) {
      debugPrint('Pusher Init Error: $e');
    }
  }

  Future<void> _resubscribeDesiredChannels() async {
    for (final channel in List<String>.from(_desiredChannels)) {
      await _subscribeInternal(channel);
    }
  }

  Future<void> subscribeToChannel(String channelName) async {
    _desiredChannels.add(channelName);
    if (!_isInitialized || _isPausedInBackground) return;
    await _subscribeInternal(channelName);
  }

  Future<void> _subscribeInternal(String channelName) async {
    if (_subscribedChannels.contains(channelName)) {
      debugPrint('ℹ️ Pusher: already subscribed locally to $channelName');
      return;
    }

    try {
      final channel = pusher.getChannel(channelName);
      if (channel != null) {
        _subscribedChannels.add(channelName);
        debugPrint(
          'ℹ️ Pusher: channel $channelName already subscribed in client',
        );
        return;
      }
    } catch (_) {
      // In case getChannel throws on some versions, continue to subscribe
    }

    try {
      await pusher.subscribe(channelName: channelName);
      _subscribedChannels.add(channelName);
      debugPrint('✅ Pusher: subscribed to $channelName');
    } catch (e) {
      if (e.toString().contains('Already subscribed')) {
        _subscribedChannels.add(channelName);
        debugPrint(
          'ℹ️ Pusher: already subscribed to $channelName (safe-ignored)',
        );
      } else {
        debugPrint('⚠️ Pusher subscribe error on $channelName: $e');
      }
    }
  }

  Future<void> unsubscribeFromChannel(String channelName) async {
    _desiredChannels.remove(channelName);
    final wasSubscribed = _subscribedChannels.remove(channelName);
    if (!wasSubscribed && !_isInitialized) return;
    try {
      await pusher.unsubscribe(channelName: channelName);
      debugPrint('🔌 Pusher: unsubscribed from $channelName');
    } catch (e) {
      debugPrint('⚠️ Pusher unsubscribe error on $channelName: $e');
    }
  }

  /// Disconnects Pusher when the app moves to background (`paused` / `detached`)
  /// while remembering active channels for automatic re-subscription on resume.
  Future<void> disconnectForBackground() async {
    _isPausedInBackground = true;
    _subscribedChannels.clear();
    _isConnected = false;
    await CallKeepaliveService.stop();
    if (!_isInitialized) return;
    try {
      await pusher.disconnect();
      debugPrint('⏸️ Pusher: disconnected for background');
    } catch (e) {
      debugPrint('⚠️ Pusher background disconnect error: $e');
    }
  }

  /// Reconnects Pusher when the app returns to foreground (`resumed`).
  Future<void> reconnect() async {
    _isPausedInBackground = false;
    if (!_isInitialized || _isConnected) return;

    final token = await SharedPrefHelper.getSecuredString(
      key: SharedPrefKeys.token,
    );
    if (token.isEmpty) return;

    try {
      await pusher.connect();
      debugPrint('▶️ Pusher: reconnected on foreground');
    } catch (e) {
      debugPrint('⚠️ Pusher reconnect error: $e');
    }
  }

  /// Full disconnect (e.g., on logout / account deletion).
  void disconnect() {
    _isPausedInBackground = false;
    _desiredChannels.clear();
    _subscribedChannels.clear();
    _isConnected = false;
    unawaited(CallKeepaliveService.stop());
    if (!_isInitialized) return;
    try {
      pusher.disconnect();
      debugPrint('🔌 Pusher: disconnected');
    } catch (e) {
      debugPrint('⚠️ Pusher disconnect error: $e');
    }
  }
}
