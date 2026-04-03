import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/core/theme/app_text_styles.dart';
import 'package:wrattel/core/widgets/app_rating_badge.dart';
import 'package:wrattel/core/widgets/custom_avatar.dart';
import 'package:wrattel/core/widgets/status_dot.dart';
import 'package:wrattel/features/teacher/data/models/teachers_response.dart';

class EliteTeacherGridCard extends StatelessWidget {
  final TeacherModelPublic teacher;

  const EliteTeacherGridCard({super.key, required this.teacher});

  bool get _isOnline => teacher.isOnline ?? false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: AppColors.primaryColor.withValues(alpha: 0.02),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(
          color: AppColors.primaryColor.withValues(alpha: 0.06),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24.r),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => Navigator.pushNamed(
              context,
              RoutesName.teacherProfileScreen,
              arguments: {
                'teacherId': teacher.id,
                'initialTabIndex': 0,
              },
            ),
            child: Stack(
              children: [
                // Premium Gradient Background (Subtle)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 100.h,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.primaryColor.withValues(alpha: 0.05),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.all(12.w),
                  child: Column(
                    children: [
                      // Avatar with Ring
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            padding: EdgeInsets.all(3.w),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.primaryColor.withValues(alpha: 0.2),
                                width: 1.5,
                              ),
                            ),
                            child: CustomAvatar(
                              radius: 40.r,
                              imageUrl: teacher.photoUrl,
                            ),
                          ),
                          Positioned(
                            bottom: 5,
                            right: 5,
                            child: Container(
                              padding: EdgeInsets.all(2.w),
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: StatusDot(isAvailable: _isOnline),
                            ),
                          ),
                          // Premium Badge
                          Positioned(
                            top: 0,
                            right: 0,
                            child: Container(
                              padding: EdgeInsets.all(4.w),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFB300),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFFFB300).withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.star_rounded,
                                size: 12.sp,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      
                      // Name
                      Text(
                        teacher.name ?? '',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleSmall.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimaryColor,
                        ),
                      ),
                      
                      SizedBox(height: 4.h),
                      
                      // Qualification / Specialty
                      Text(
                        teacher.qualification ?? teacher.specialties?.firstOrNull?.name ?? '',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 10.sp,
                          color: AppColors.textSecondaryColor,
                        ),
                      ),
                      
                      const Spacer(),
                      
                      // Rating
                      AppRatingBadge(
                        rating: teacher.rating?.toDouble() ?? 0.0,
                        backgroundColor: AppColors.primaryColor.withValues(alpha: 0.05),
                      ),
                      
                      SizedBox(height: 12.h),
                      
                      // Action Button
                      GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            RoutesName.teacherProfileScreen,
                            arguments: {
                              'teacherId': teacher.id,
                              'initialTabIndex': 1,
                            },
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(vertical: 8.h),
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor,
                            borderRadius: BorderRadius.circular(12.r),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryColor.withValues(alpha: 0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            'حجز الآن',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.buttonSmall.copyWith(
                              fontSize: 11.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
