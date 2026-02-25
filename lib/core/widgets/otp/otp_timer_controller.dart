import 'dart:async';

import 'package:flutter/material.dart';

class OtpTimerController extends ChangeNotifier {
  OtpTimerController({this.seconds = 600}) {
    _start();
  }

  final int seconds;
  late int secondsLeft = seconds;
  Timer? _timer;

  void _start() {
    _timer?.cancel();
    secondsLeft = seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (secondsLeft == 0) return t.cancel();
      secondsLeft--;
      notifyListeners();
    });
  }

  void restart() => _start();

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}