import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';

class NotificationButton extends StatelessWidget {
  const NotificationButton({super.key, this.count = 0, this.onTap});

  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48.w,
      height: 48.h,
      margin: EdgeInsets.only(left: AppDimensions.marginM.w),
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.primaryColor.withValues(alpha: 0.1),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimensions.radiusCircular),
        onTap: onTap,
        child: Center(
          child: Badge(
            isLabelVisible: count > 0,
            backgroundColor: AppColors.errorColor,
            label: Text(
              count > 99 ? '99+' : '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 8,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              color: AppColors.primaryColor,
              size: 26.sp,
            ),
          ),
        ),
      ),
    );
  }
}
