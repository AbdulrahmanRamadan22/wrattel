import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pinput/pinput.dart';
import 'package:wrattel/core/theme/app_colors.dart';

class AppOtpPinput extends StatelessWidget {
  const AppOtpPinput({
    super.key,
    required this.controller,
    required this.onChanged,
    this.length = 4,
    this.onCompleted,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onCompleted;
  final int length;

  PinTheme get _defaultTheme => PinTheme(
    width: 60.w,
    height: 60.h,
    textStyle: TextStyle(
      fontSize: 26.sp,
      fontWeight: FontWeight.w900,
      color: AppColors.primaryColor,
      fontFamily: 'Cairo',
    ),
    decoration: BoxDecoration(
      color: AppColors.backgroundColor,
      borderRadius: BorderRadius.circular(16.r),
      border: Border.all(color: AppColors.borderColor, width: 1.2),
    ),
  );

  PinTheme get _focusedTheme => _defaultTheme.copyWith(
    decoration: BoxDecoration(
      color: AppColors.primaryColor.withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(16.r),
      border: Border.all(color: AppColors.primaryColor, width: 2),
      boxShadow: [
        BoxShadow(
          color: AppColors.primaryColor.withValues(alpha: 0.15),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
  );

  PinTheme get _submittedTheme => _defaultTheme.copyWith(
    decoration: BoxDecoration(
      color: AppColors.primaryColor.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(16.r),
      border: Border.all(color: AppColors.primaryColor, width: 1.5),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Pinput(
        length: length,
        controller: controller,
        defaultPinTheme: _defaultTheme,
        focusedPinTheme: _focusedTheme,
        submittedPinTheme: _submittedTheme,
        keyboardType: TextInputType.number,
        hapticFeedbackType: HapticFeedbackType.lightImpact,
        animationCurve: Curves.easeInOut,
        animationDuration: const Duration(milliseconds: 200),
        onChanged: onChanged,
        onCompleted: onCompleted,
        
         
      
      ),
    );
  }
}
