import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';

class CustomMenuButton extends StatelessWidget {
  const CustomMenuButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        right: AppDimensions.paddingM.w,
        top: AppDimensions.paddingXS.h,
        bottom: AppDimensions.paddingXS.h,
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.primaryColor,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Icon(
            Icons.menu_rounded,
            color: AppColors.textOnPrimary,
            size: 26.sp,
          ),
        ),
      ),
    );
  }
}
