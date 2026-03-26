import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/theme/app_text_styles.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_rating_badge.dart';

class BottomRow extends StatelessWidget {
  const BottomRow({super.key, required this.rating, required this.onBook});

  final double rating;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            AppRatingBadge(rating: rating),
            Container(
              margin: EdgeInsets.symmetric(horizontal: 6.w),
              width: 1,
              height: 10.h,
              color: Colors.grey[300],
            ),
            Text(
              '120 طالب',
              style: TextStyle(
                fontSize: 10.sp,
                color: AppColors.textSecondaryColor,
              ),
            ),
          ],
        ),
        AppButton(
          buttonText: 'حجز موعد',
          onPressed: onBook,
          borderRadius: 10,
          buttonWidth: 100.w,
          buttonHeight: 32.h,
          verticalPadding: 0,
          textStyle: AppTextStyles.buttonSmall.copyWith(color: Colors.white),
          suffixIcon: Icon(
            Icons.calendar_month_rounded,

            color: Colors.white,
            size: 16.sp,
          ),
        ),
      ],
    );
  }
}
