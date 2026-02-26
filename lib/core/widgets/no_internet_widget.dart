import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import 'package:wrattel/core/theme/app_colors.dart';

class NoInternetWidget extends StatelessWidget {
  const NoInternetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Lottie.asset(
              'assets/lottie/offline.json',
              width: 0.7.sw,
              fit: BoxFit.contain,
            ),
            SizedBox(height: 40.h),
            Text(
              'لا يوجد اتصال بالإنترنت',
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimaryColor,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              'يرجى التحقق من اتصالك بالشبكة للمتابعة',
              style: TextStyle(
                fontSize: 16.sp,
                color: AppColors.textSecondaryColor,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 48.h),
            // Optional: Add a button to retry or open settings
          ],
        ),
      ),
    );
  }
}
