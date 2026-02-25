import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

Future<dynamic> showLoadingDialog(BuildContext context) {
  return showDialog(
    context: context,
    builder: (context) => Center(
      child: RepaintBoundary(
        child: Lottie.asset(
          'assets/lottie/loading.json',
          width: 200,
          height: 200,
        ),
      ),
    ),
  );
}