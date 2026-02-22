import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/theme/app_text_styles.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_rating_badge.dart';
import '../../../../core/widgets/custom_avatar.dart';
import '../../../../core/widgets/status_dot.dart';

class TeacherItemCard extends StatelessWidget {
  const TeacherItemCard({
    super.key,
    required this.name,
    required this.status,
    required this.rating,
    this.imageUrl,
    this.onBookTap,
  });

  final String name;
  final String status;
  final double rating;
  final String? imageUrl;
  final VoidCallback? onBookTap;

  bool get _isAvailable => status.contains('متاح');
  String get _displayStatus => status.split('-').first.trim();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220.w,
      margin: EdgeInsets.only(left: 12.w),
      padding: EdgeInsets.symmetric(
        horizontal: 8.w,
        vertical: 6.h,
      ), // ✅ قلل الـ vertical

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Stack(
            children: [
              CustomAvatar(radius: 24.r),
              Positioned(
                bottom: 2,
                right: 2,
                child: StatusDot(isAvailable: _isAvailable),
              ),
            ],
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min, // ✅ مش بياخد أكبر من اللازم
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 11.sp,
                    height: 1.2, //
                    color: AppColors.textPrimaryColor,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  _displayStatus,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.sp,
                    height: 1.2, // ✅ قلل الـ height
                    color: AppColors.textSecondaryColor,
                  ),
                ),
                SizedBox(height: 4.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppRatingBadge(rating: rating),
                    AppButton(
                      buttonText: 'حجز',
                      onPressed: onBookTap,
                      textStyle: AppTextStyles.buttonSmall,
                      buttonWidth: 40.w,
                      buttonHeight: 28.h,
                      borderRadius: 20,
                      verticalPadding: 0,
                      
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
