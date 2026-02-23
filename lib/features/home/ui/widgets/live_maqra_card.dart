import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';

class LiveMaqraCard extends StatelessWidget {
  const LiveMaqraCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.lightYellow.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.warningLight),
      ),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: AppColors.textPrimaryColor,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.play_arrow_rounded,
              color: Colors.white,
              size: 28.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'مقرأة الفجر المباشرة',
                  style: AppTextStyles.labelMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Text(
                      '432 مشارك الآن',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondaryColor,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Container(
                      width: 8.w,
                      height: 8.w,
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          AppButton(
            buttonText: 'انضم',
            onPressed: () {},
            textStyle: AppTextStyles.buttonMedium.copyWith(
              color: AppColors.primaryColor,
              height: 1,
            ),
            buttonWidth: 80.w,
            buttonHeight: 32.h,
            verticalPadding: 0,
            backgroundColor: AppColors.iconOnPrimary,
            borderColor: AppColors.borderColor,
          ),
        ],
      ),
    );
  }
}
