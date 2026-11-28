import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// [CallKeepaliveService]
///
/// Flutter-side bridge to the native Android [CallKeepAliveService].
/// Calls [start] when Pusher connects successfully so the foreground
/// service keeps the WebSocket alive in the background.
/// Calls [stop] on logout to release the foreground service notification.
///
/// Only active on Android; all calls are no-ops on other platforms.
class CallKeepaliveService {
  CallKeepaliveService._();

  static const MethodChannel _channel =
      MethodChannel('com.wartilstudent.app/keepalive');

  /// Start the Android foreground service (keeps Pusher WS alive).
  static Future<void> start() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('start');
      debugPrint('✅ CallKeepaliveService: foreground service started');
    } on PlatformException catch (e) {
      debugPrint('⚠️ CallKeepaliveService.start error: ${e.message}');
    } on MissingPluginException catch (e) {
      debugPrint('ℹ️ CallKeepaliveService.start: MissingPluginException (ignored): $e');
    } catch (e) {
      debugPrint('⚠️ CallKeepaliveService.start error: $e');
    }
  }

  /// Stop the Android foreground service (called on logout).
  static Future<void> stop() async {
    if (!Platform.isAndroid) return;
    try {
      await _channel.invokeMethod<void>('stop');
      debugPrint('✅ CallKeepaliveService: foreground service stopped');
    } on PlatformException catch (e) {
      debugPrint('⚠️ CallKeepaliveService.stop error: ${e.message}');
    } on MissingPluginException catch (e) {
      debugPrint('ℹ️ CallKeepaliveService.stop: MissingPluginException (ignored): $e');
    } catch (e) {
      debugPrint('⚠️ CallKeepaliveService.stop error: $e');
    }
  }
}

