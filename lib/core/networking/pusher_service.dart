import 'dart:convert';
import 'package:pusher_channels_flutter/pusher_channels_flutter.dart';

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
