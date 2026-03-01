import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_shimmer.dart';

class NextSessionCard extends StatelessWidget {
  const NextSessionCard({
    super.key,
    required this.sheikhName,
    required this.sessionTime,
    this.onJoin,
    this.isLoading = false,
  });

  final String sheikhName;
  final String sessionTime;
  final VoidCallback? onJoin;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      isLoading: isLoading,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: AppColors.primaryColorDark,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'جلستك القادمة',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
                SizedBox(height: 4.h),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      sheikhName,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      ' | ',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.6),
                      ),
                    ),
                    Text(
                      sessionTime,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ],
            ),
  
            AppButton(
              buttonText: 'دخول الآن',
              onPressed: onJoin,
              backgroundColor: Colors.white,
              borderColor: Colors.transparent,
              borderRadius: 12.r,
              buttonWidth: 90.w,
              buttonHeight: 38.h,
              verticalPadding: 0,
              textStyle: AppTextStyles.buttonMedium.copyWith(
                color: AppColors.primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
