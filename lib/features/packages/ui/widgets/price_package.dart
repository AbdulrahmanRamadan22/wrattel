import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_font_weight.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../data/models/package_plan.dart';

class PricePackage extends StatelessWidget {
  final PackagePlan package;

  const PricePackage({super.key, required this.package});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (package.hasDiscount == true)
              Text(
                '${package.localOriginalPrice?.toInt()}',
                style: AppTextStyles.bodySmall.copyWith(
                  fontWeight: AppFontWeight.semiBold,
                  decoration: TextDecoration.lineThrough,
                ),
              ),

            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '${package.currencyCode}',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryColor,
                  ),
                ),
                SizedBox(width: 4.w),
                Text(
                  '${package.localFinalPrice.toInt()}',
                  style: AppTextStyles.headlineMedium.copyWith(
                    fontSize: (package.isBestSeller ?? false) ? 28.sp : 24.sp,
                    letterSpacing: -1,
                    color: AppColors.primaryColor,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
