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
          onEvent(event.channelName, event.eventName, event.data);
        },
        onAuthorizer: (channelName, socketId, options) async {
          final token = await SharedPrefHelper.getSecuredString(
            key: SharedPrefKeys.token,
          );

          try {
            final response = await Dio().post(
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
            return response.data;
          } catch (e) {
            debugPrint('Pusher Auth Error: $e');
            return null;
          }
        },
      );

      await pusher.connect();
    } catch (e) {
      debugPrint('Pusher Init Error: $e');
    }
  }

  Future<void> subscribeToChannel(String channelName) async {
    await pusher.subscribe(channelName: channelName);
  }

  Future<void> unsubscribeFromChannel(String channelName) async {
    await pusher.unsubscribe(channelName: channelName);
  }

  void disconnect() {
    pusher.disconnect();
  }
}
