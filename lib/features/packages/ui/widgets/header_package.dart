import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../data/models/package_plan.dart';

class HeaderPackage extends StatelessWidget {
  const HeaderPackage({super.key, required this.package});

  final PackagePlan package;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(color: const Color(0xFFFAFAFA)),
      child: Row(
        children: [
          // Package tier icon
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: AppColors.disabledColor,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(
              Icons.workspace_premium_rounded,
              color: AppColors.iconOnPrimary,
              size: 16.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            package.name ?? '',
            style: AppTextStyles.titleSmall.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
