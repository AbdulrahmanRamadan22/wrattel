import 'package:dio/dio.dart';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';
import 'package:wrattel/core/cache/shared_pref.dart';
import 'package:wrattel/core/cache/shared_pref_keys.dart';
import 'package:wrattel/core/config/env_config.dart';

class PusherService {
  late PusherChannelsFlutter pusher;
  
  static final PusherService _instance = PusherService._internal();
  factory PusherService() => _instance;
  PusherService._internal() {
    pusher = PusherChannelsFlutter.getInstance();
  }

  Future<void> initPusher({
    required String apiKey,
    required String cluster,
    required Function(String channelName, String eventName, dynamic data) onEvent,
  }) async {
    try {
      await pusher.init(
        apiKey: apiKey,
        cluster: cluster,
        onEvent: (event) {
          onEvent(event.channelName, event.eventName, event.data);
        },
        onAuthorizer: (channelName, socketId, options) async {
          final token = await SharedPrefHelper.getSecuredString(key: SharedPrefKeys.token);
          
          try {
            final response = await Dio().post(
              "${EnvConfig.apiBaseUrl}broadcasting/auth",
              data: {
                "socket_id": socketId,
                "channel_name": channelName,
              },
              options: Options(
                headers: {
                  "Content-Type": "application/json",
                  "Accept": "application/json",
                  "Authorization": "Bearer $token",
                },
              ),
            );
            return response.data;
          } catch (e) {
            print("Pusher Auth Error: $e");
            return null;
          }
        },
      );
      await pusher.connect();
    } catch (e) {
      print("Pusher Init Error: $e");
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
