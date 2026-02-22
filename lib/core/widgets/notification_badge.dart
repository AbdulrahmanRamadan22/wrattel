import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/core/theme/app_text_styles.dart';

class NotificationBadge extends StatelessWidget {
  const NotificationBadge({super.key, required this.count});

  final int count;

  String get _label => count > 99 ? '99+' : '$count';

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 6.h,
      right: 6.w,
      child: Container(
        constraints: BoxConstraints(minWidth: 16.w),
        height: 16.w,
        padding: EdgeInsets.symmetric(horizontal: 3.w),
        decoration: BoxDecoration(
          color: AppColors.errorColor,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: AppColors.lightMint, width: 1.5),
        ),
        child: Center(
          child: Text(
            _label,
            style: AppTextStyles.caption.copyWith(
              color: Colors.white,
              fontSize: 8.sp,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}
