import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/core/theme/app_text_styles.dart';
import 'package:wrattel/features/home/data/models/tracks_response.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import '../../../../core/widgets/app_button.dart';

class TrackDetailsBottomSheet extends StatelessWidget {
  final TrackModel track;
  final IconData icon;
  final Color iconColor;

  const TrackDetailsBottomSheet({
    super.key,
    required this.track,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      child: Stack(
        children: [
          // Decorative background element
          Positioned(
            top: -50,
            left: -50,
            child: Container(
              width: 150.r,
              height: 150.r,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 12.h),
              Center(
                child: Container(
                  width: 45.w,
                  height: 4.5.h,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              SizedBox(height: 25.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(14.w),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [iconColor, iconColor.withValues(alpha: 0.8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(15.r),
                        boxShadow: [
                          BoxShadow(
                            color: iconColor.withValues(alpha: 0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(icon, color: Colors.white, size: 30.sp),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            track.name ?? '',
                            style: AppTextStyles.titleSmall.copyWith(
                              fontWeight: FontWeight.w900,
                              fontSize: 19.sp,
                              color: AppColors.textPrimaryColor,
                            ),
                          ),
                          if (track.marketingValue != null)
                            Container(
                              margin: EdgeInsets.only(top: 6.h),
                              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                              decoration: BoxDecoration(
                                color: AppColors.primaryColor.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(color: AppColors.primaryColor.withValues(alpha: 0.2)),
                              ),
                              child: Text(
                                track.marketingValue!,
                                style: TextStyle(
                                  color: AppColors.primaryColor,
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 30.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: AppColors.backgroundColor.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: AppColors.borderColor.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      _buildDetailRow(
                        Icons.groups_rounded, 
                        'الفئة المستهدفة', 
                        track.targetGroup ?? 'جميع المستويات',
                        Colors.blue,
                      ),
                      Divider(height: 24.h, color: AppColors.borderColor.withValues(alpha: 0.5)),
                      _buildDetailRow(
                        Icons.calendar_month_rounded, 
                        'تاريخ الإطلاق', 
                        track.createdAt ?? 'قريباً',
                        Colors.orange,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 24.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 4.w,
                          height: 16.h,
                          decoration: BoxDecoration(
                            color: iconColor,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'عن المسار التعليمي',
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimaryColor,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      track.description ?? '',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondaryColor,
                        height: 1.7,
                        fontSize: 13.5.sp,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 35.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: AppButton(
                  buttonText: 'بدء الرحلة التعليمية',
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pushNamed(
                      context,
                      RoutesName.trackTeachersScreen,
                      arguments: {
                        'trackId': track.id ?? 0,
                        'trackName': track.name ?? '',
                      },
                    );
                  },
                  borderRadius: 18,
                  buttonHeight: 52.h,
                  textStyle: AppTextStyles.buttonLarge.copyWith(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              SizedBox(height: 30.h),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, Color color) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 18.sp, color: color),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: AppColors.textSecondaryColor,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textPrimaryColor,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
