import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../data/models/package_plan.dart';

class DiscountBadge extends StatelessWidget {
  const DiscountBadge({super.key, required this.package});

  final PackagePlan package;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: AppColors.errorColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(14.5.r),
            bottomRight: Radius.circular(12.r),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.errorColor.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'خصم ${package.discountPercent}%',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textOnPrimary,
                fontWeight: FontWeight.bold,
                letterSpacing: 0,
                fontSize: 12.sp,
              ),
            ),
            SizedBox(width: 4.w),
            Icon(
              Icons.local_offer_rounded,
              color: AppColors.iconOnPrimary,
              size: 14.sp,
            ),
          ],
        ),
      ),
    );
  }
}