import 'dart:async';

import 'package:flutter/material.dart';

class OtpTimerController extends ChangeNotifier {
  OtpTimerController({this.seconds = 600, int? initialSeconds}) {
    _start(initialSeconds ?? seconds);
  }

  final int seconds;
  late int secondsLeft = 0;
  Timer? _timer;

  void _start(int startSeconds) {
    _timer?.cancel();
    secondsLeft = startSeconds > 0 ? startSeconds : 0;
    if (secondsLeft == 0) {
      notifyListeners();
      return;
    }
    notifyListeners();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (secondsLeft <= 0) {
        t.cancel();
        return;
      }
      secondsLeft--;
      notifyListeners();
      if (secondsLeft == 0) {
        t.cancel();
      }
    });
  }

  void restart({int? customSeconds}) => _start(customSeconds ?? seconds);

  void setRemainingSeconds(int remaining) => _start(remaining);

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}