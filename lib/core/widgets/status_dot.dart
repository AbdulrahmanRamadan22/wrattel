// lib/core/widgets/status_dot.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_colors.dart';

class StatusDot extends StatelessWidget {
  const StatusDot({
    super.key,
    required this.isAvailable,
    this.size = 12,
  });

  final bool isAvailable;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.w,
      height: size.w,
      decoration: BoxDecoration(
        color: isAvailable ? AppColors.successColor : AppColors.errorColor,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
    );
  }
}