import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/core/theme/app_text_styles.dart';
import 'package:wrattel/features/teacher/data/models/teachers_response.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_rating_badge.dart';
import '../../../../core/widgets/custom_avatar.dart';
import '../../../../core/widgets/status_dot.dart';

class TeacherItemCard extends StatelessWidget {
  const TeacherItemCard({
    super.key,
    required this.teacher,
    this.onBookTap,
  });

  final TeacherModelPublic teacher;
  final VoidCallback? onBookTap;

  bool get _isAvailable => teacher.isOnline ?? false;
  String get _displayStatus {
    if (teacher.specialties != null && teacher.specialties!.isNotEmpty) {
      return teacher.specialties!.first.name ?? '';
    }
    return teacher.qualification ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(
          context,
          RoutesName.teacherProfileScreen,
          arguments: {
            'teacher': teacher,
            'initialTabIndex': 0,
          },
        );
      },
      child: Container(
        width: 220.w,
        margin: EdgeInsets.only(left: 12.w),
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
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
                CustomAvatar(
                  radius: 22.r,
                  imageUrl: teacher.photoUrl,
                ),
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
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    teacher.name ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 11.sp,
                      height: 1.2,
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
                      height: 1.2,
                      color: AppColors.textSecondaryColor,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppRatingBadge(rating: teacher.rating?.toDouble() ?? 0.0),
                      AppButton(
                        buttonText: 'حجز',
                        onPressed: onBookTap ?? () {
                          Navigator.pushNamed(
                            context,
                            RoutesName.teacherProfileScreen,
                            arguments: {
                              'teacher': teacher,
                              'initialTabIndex': 1,
                            },
                          );
                        },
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
      ),
    );
  }
}
