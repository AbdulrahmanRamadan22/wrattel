import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/features/teacher/data/models/teachers_response.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_rating_badge.dart';
import '../../../../core/widgets/custom_avatar.dart';
import '../../../../core/widgets/status_dot.dart';

class TeacherItemCard extends StatelessWidget {
  const TeacherItemCard({super.key, required this.teacher, this.onBookTap});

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
    return Container(
      width: 230.w, // More compact
      margin: EdgeInsets.only(left: 12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          // Main soft shadow
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
          // Glow shadow
          BoxShadow(
            color: AppColors.primaryColor.withValues(alpha: 0.04),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
        border: Border.all(
          color: AppColors.primaryColor.withValues(alpha: 0.08),
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Material(
          color: Colors.transparent,

          child: InkWell(
            onTap: () {
              Navigator.pushNamed(
                context,
                RoutesName.teacherProfileScreen,
                arguments: {'teacherId': teacher.id, 'initialTabIndex': 0},
              );
            },
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 10.0.w,
                vertical: 12.0.h,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar with Premium Gradient Border
                  Container(
                    padding: EdgeInsets.all(2.w),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryColor.withValues(alpha: 0.5),
                          AppColors.primaryColor.withValues(alpha: 0.1),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Stack(
                      children: [
                        CustomAvatar(radius: 24.r, imageUrl: teacher.photoUrl),
                        Positioned(
                          bottom: 2,
                          right: 2,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: StatusDot(isAvailable: _isAvailable),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  // Info Column
                  Expanded(
                    child: Column(
                      spacing: 0,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        SizedBox(height: 2.h), // Top offset
                        Text(
                          teacher.name ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 13.sp,
                            color: AppColors.textPrimaryColor,
                            height: 1.1,
                            letterSpacing: -0.1,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Row(
                          children: [
                            Icon(
                              Icons.stars_rounded,
                              size: 12.sp,
                              color: const Color(0xFFFFB300),
                            ),
                            SizedBox(width: 4.w),
                            Expanded(
                              child: Text(
                                _displayStatus,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 6.h),
                        // Rating & Action Row
                        Row(
                          spacing: 0,
                          children: [
                            AppRatingBadge(
                              rating: teacher.rating?.toDouble() ?? 0.0,
                            ),
                            const Spacer(),
                            AppButton(
                              buttonText: 'حجز الآن',
                              onPressed:
                                  onBookTap ??
                                  () {
                                    Navigator.pushNamed(
                                      context,
                                      RoutesName.teacherProfileScreen,
                                      arguments: {
                                        'teacherId': teacher.id,
                                        'initialTabIndex': 1,
                                      },
                                    );
                                  },
                              textStyle: TextStyle(
                                fontSize: 9.sp,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                fontFamily: 'Cairo',
                              ),
                              buttonWidth: 65,
                              buttonHeight: 26.h,
                              borderRadius: 12.r,
                              backgroundColor: AppColors.primaryColor,
                              verticalPadding: 0,
                              horizontalPadding: 4,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
