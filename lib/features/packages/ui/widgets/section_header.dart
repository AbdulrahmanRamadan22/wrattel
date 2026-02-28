// ─── Section Header ───────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Title and subtitle shown above the packages list.
class SectionHeaderPackages extends StatelessWidget {
  const SectionHeaderPackages({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'باقات التعلم المتميزة',
            style: AppTextStyles.titleSmall.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            'اختر الباقة التي تناسب تطلعاتك التعليمية',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondaryColor,
            ),
          ),
        ],
      ),
    );
  }
}