 import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';

  class BuildFooterInfoPackages extends StatelessWidget {
    const BuildFooterInfoPackages({super.key});
  
    @override
    Widget build(BuildContext context) {
      return Container(
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.primaryColor.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Icon(Icons.security_rounded, color: AppColors.primaryColor, size: 32.sp),
          SizedBox(height: 12.h),
          Text(
            'عملية دفع آمنة 100%',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimaryColor,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'جميع معاملاتنا المالية مشفرة وآمنة وفقاً لأعلى المعايير العالمية. نحن لا نشارك بياناتك مع أي طرف ثالث.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.sp,
              color: AppColors.textSecondaryColor,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
    }
  }