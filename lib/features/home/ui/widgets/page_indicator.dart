import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';

class PageIndicator extends StatelessWidget {
  const PageIndicator({
    super.key,
    required int currentPromoPage,
  }) : _currentPromoPage = currentPromoPage;

  final int _currentPromoPage;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 3.w),
          width: _currentPromoPage == index ? 20.w : 6.w,
          height: 6.w,
          decoration: BoxDecoration(
            color: _currentPromoPage == index
                ? AppColors.primaryColor
                : AppColors.primaryColor.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(3.r),
          ),
        );
      }),
    );
  }
}