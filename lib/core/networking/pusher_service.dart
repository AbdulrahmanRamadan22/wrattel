import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:wrattel/core/cache/shared_pref.dart';
import 'package:wrattel/core/cache/shared_pref_keys.dart';
import 'package:wrattel/core/config/env_config.dart';

/// [PusherService]
///
/// Singleton wrapper around [PusherChannelsFlutter].
/// Handles:
/// - Initialisation with private-channel auth via REST API
/// - Channel subscription / unsubscription
/// - Calling [onConnected] once the WebSocket handshake succeeds
///   (used to trigger [CallKeepaliveService.start])
class PusherService {
  late PusherChannelsFlutter pusher;

  static final PusherService _instance = PusherService._internal();
  factory PusherService() => _instance;
  PusherService._internal() {
    pusher = PusherChannelsFlutter.getInstance();
  }

  /// Optional callback fired once after a successful Pusher connection.
  void Function()? onConnected;

  final List<Function(String channelName, String eventName, dynamic data)> _eventHandlers = [];

  void addEventHandler(Function(String channelName, String eventName, dynamic data) handler) {
    if (!_eventHandlers.contains(handler)) {
      _eventHandlers.add(handler);
    }
  }

  void removeEventHandler(Function(String channelName, String eventName, dynamic data) handler) {
    _eventHandlers.remove(handler);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Public API
  // ─────────────────────────────────────────────────────────────────────────

  Future<void> initPusher({
    required String apiKey,
    required String cluster,
    required Function(String channelName, String eventName, dynamic data) onEvent,
    void Function()? onConnected,
  }) async {
    this.onConnected = onConnected;
    addEventHandler(onEvent);

    try {
      await pusher.init(
        apiKey: apiKey,
        cluster: cluster,
        useTLS: true,
        onConnectionStateChange: (currentState, previousState) {
          debugPrint('Pusher state: $previousState → $currentState');
          if (currentState == 'CONNECTED') {
            // Fire the keep-alive hook once connected
            this.onConnected?.call();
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
            debugPrint('🔑 Pusher Auth Success for [$channelName] -> status: ${response.statusCode}');
            final data = response.data;
            if (data is Map && data['auth'] is String && (data['auth'] as String).isNotEmpty) {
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
            debugPrint('⚠️ Pusher Auth invalid payload on [$channelName]: $data');
            return null;
          } catch (e) {
            debugPrint('⚠️ Pusher Auth Error on [$channelName]: $e');
            return null;
          }
        },
      );

      await pusher.connect();
    } catch (e) {
      debugPrint('Pusher Init Error: $e');
    }
  }

  /// Set of locally tracked subscribed channels to avoid duplicate calls
  final Set<String> _subscribedChannels = {};

  Future<void> subscribeToChannel(String channelName) async {
    if (_subscribedChannels.contains(channelName)) {
      debugPrint('ℹ️ Pusher: already subscribed locally to $channelName');
      return;
    }

    try {
      final channel = pusher.getChannel(channelName);
      if (channel != null) {
        _subscribedChannels.add(channelName);
        debugPrint('ℹ️ Pusher: channel $channelName already subscribed in client');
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
        debugPrint('ℹ️ Pusher: already subscribed to $channelName (safe-ignored)');
      } else {
        debugPrint('⚠️ Pusher subscribe error on $channelName: $e');
      }
    }
  }

  Future<void> unsubscribeFromChannel(String channelName) async {
    _subscribedChannels.remove(channelName);
    try {
      await pusher.unsubscribe(channelName: channelName);
    } catch (e) {
      debugPrint('⚠️ Pusher unsubscribe error on $channelName: $e');
    }
  }

  void disconnect() {
    _subscribedChannels.clear();
    try {
      pusher.disconnect();
    } catch (e) {
      debugPrint('⚠️ Pusher disconnect error: $e');
    }
  }
}
