import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';

class PageIndicator extends StatelessWidget {
  const PageIndicator({
    super.key,
    required this.count,
    required this.currentPromoPage,
  });

  final int count;
  final int currentPromoPage;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 3.w),
          width: currentPromoPage == index ? 20.w : 6.w,
          height: 6.w,
          decoration: BoxDecoration(
            color: currentPromoPage == index
                ? AppColors.primaryColor
                : AppColors.primaryColor.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(3.r),
          ),
        );
      }),
    );
  }
}
