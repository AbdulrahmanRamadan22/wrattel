import 'dart:io';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Plays call sound effects (outgoing ringback tone and teacher-joined alert)
/// through the active Agora [RtcEngine] so they respect the call audio session.
class CallSoundHelper {
  CallSoundHelper._();

  static const int _ringbackSoundId = 1;
  static const int _joinedSoundId = 2;

  static const String _ringbackAsset = 'assets/sounds/ringback.wav';
  static const String _joinedAsset = 'assets/sounds/teacher_joined.wav';

  static String? _ringbackPath;
  static String? _joinedPath;
  static bool _isRingbackPlaying = false;

  static Future<String?> _ensureAssetFile(String assetPath, String fileName) async {
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$fileName');
      if (!await file.exists()) {
        final data = await rootBundle.load(assetPath);
        await file.writeAsBytes(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          flush: true,
        );
      }
      return file.path;
    } catch (e) {
      debugPrint('⚠️ CallSoundHelper._ensureAssetFile($assetPath) error: $e');
      return null;
    }
  }

  /// Starts the looping outgoing ringback tone for private calls.
  static Future<void> startRingback(RtcEngine engine) async {
    if (_isRingbackPlaying) return;
    try {
      _ringbackPath ??= await _ensureAssetFile(_ringbackAsset, 'call_ringback.wav');
      final path = _ringbackPath;
      if (path == null) return;

      _isRingbackPlaying = true;
      await engine.playEffect(
        soundId: _ringbackSoundId,
        filePath: path,
        loopCount: -1,
        pitch: 1.0,
        pan: 0.0,
        gain: 85,
        publish: false,
      );
    } catch (e) {
      _isRingbackPlaying = false;
      debugPrint('⚠️ CallSoundHelper.startRingback error: $e');
    }
  }

  /// Stops the outgoing ringback tone if it is currently playing.
  static Future<void> stopRingback(RtcEngine engine) async {
    if (!_isRingbackPlaying) return;
    _isRingbackPlaying = false;
    try {
      await engine.stopEffect(_ringbackSoundId);
    } catch (e) {
      debugPrint('⚠️ CallSoundHelper.stopRingback error: $e');
    }
  }

  /// Stops any ringback tone, vibrates, and plays a chime when the teacher joins.
  static Future<void> playTeacherJoined(RtcEngine engine) async {
    await stopRingback(engine);
    try {
      await HapticFeedback.heavyImpact();
    } catch (_) {}
    try {
      _joinedPath ??= await _ensureAssetFile(_joinedAsset, 'call_teacher_joined.wav');
      final path = _joinedPath;
      if (path == null) return;

      await engine.playEffect(
        soundId: _joinedSoundId,
        filePath: path,
        loopCount: 0,
        pitch: 1.0,
        pan: 0.0,
        gain: 100,
        publish: false,
      );
    } catch (e) {
      debugPrint('⚠️ CallSoundHelper.playTeacherJoined error: $e');
    }
  }

  /// Resets state and stops any active effects when leaving the call.
  static Future<void> stopAll(RtcEngine engine) async {
    _isRingbackPlaying = false;
    try {
      await engine.stopAllEffects();
    } catch (_) {}
  }
}
