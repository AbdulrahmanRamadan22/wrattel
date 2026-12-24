import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/teacher/data/models/teachers_response.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/routing/routes_name.dart';
import '../../../home/logic/home_cubit.dart';

class TeacherCard extends StatelessWidget {
  final TeacherModelPublic teacher;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;

  const TeacherCard({
    super.key,
    required this.teacher,
    this.isFavorite = false,
    this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(
          context,
          RoutesName.teacherProfileScreen,
          arguments: {
            'teacherId': teacher.id,
            'initialTabIndex': 0,
          },
        );
      },
      borderRadius: BorderRadius.circular(20.r),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: AppColors.surfaceColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.borderColor, width: 1),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryColor.withValues(alpha: 0.06),
              blurRadius: 24,
              offset: const Offset(0, 12),
              spreadRadius: -4,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(14.w),
                child: Column(
                  children: [
                    TeacherCardHeader(
                      teacher: teacher,
                      isFavorite: isFavorite,
                      onFavoriteToggle: onFavoriteToggle,
                    ),
                    SizedBox(height: 14.h),
                    CallButtonsRow(teacher: teacher),
                  ],
                ),
              ),

              TeacherCardFooter(
                rating: teacher.rating?.toDouble() ?? 0.0,
                teacher: teacher,
              ),
              SizedBox(height: 14.h),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class TeacherCardHeader extends StatelessWidget {
  final TeacherModelPublic teacher;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;

  const TeacherCardHeader({
    super.key,
    required this.teacher,
    required this.isFavorite,
    this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TeacherAvatar(
          imageUrl: teacher.photoUrl ?? '',
          isOnline: teacher.isOnline ?? false,
        ),
        SizedBox(width: 14.w),
        Expanded(child: TeacherInfo(teacher: teacher)),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onFavoriteToggle,
            customBorder: const CircleBorder(),
            child: Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: isFavorite
                    ? AppColors.errorColor.withValues(alpha: 0.1)
                    : AppColors.dividerColor.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: isFavorite
                    ? AppColors.errorColor
                    : AppColors.iconSecondary,
                size: 22.sp,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Avatar ───────────────────────────────────────────────────────────────────

class TeacherAvatar extends StatelessWidget {
  final String imageUrl;
  final bool isOnline;

  const TeacherAvatar({
    super.key,
    required this.imageUrl,
    required this.isOnline,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: 50.w,
          height: 50.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18.r),
            child: imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: AppColors.borderColor.withValues(alpha: 0.1),
                    ),
                    errorWidget: (context, url, error) => Image.asset(
                      'assets/images/default_avatar.jpg',
                      fit: BoxFit.cover,
                    ),
                  )
                : Image.asset(
                    'assets/images/default_avatar.jpg',
                    fit: BoxFit.cover,
                  ),
          ),
        ),
        Positioned(
          bottom: 2,
          right: 2,
          child: Container(
            width: 14.w,
            height: 14.w,
            decoration: BoxDecoration(
              color: isOnline ? AppColors.successColor : Colors.grey[400],
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Info ─────────────────────────────────────────────────────────────────────

class TeacherInfo extends StatelessWidget {
  final TeacherModelPublic teacher;

  const TeacherInfo({super.key, required this.teacher});

  @override
  Widget build(BuildContext context) {
   

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                teacher.name ?? '',
                style: AppTextStyles.labelMedium.copyWith(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimaryColor,
                  fontFamily: 'Cairo',
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: 6.w),
            NationalityBadge(nationality: teacher.country ?? ''),
          ],
        ),
      
        SizedBox(height: 6.h),
        OnlineBadge(isOnline: teacher.isOnline ?? false),
      ],
    );
  }
}

// ─── Nationality Badge ────────────────────────────────────────────────────────

class NationalityBadge extends StatelessWidget {
  final String nationality;

  const NationalityBadge({super.key, required this.nationality});

  static String _localizeCountry(String code) {
    switch (code.trim().toUpperCase()) {
      case 'EG':
        return 'مصر';
      case 'SA':
        return 'السعودية';
      case 'SY':
        return 'سوريا';
      case 'MA':
        return 'المغرب';
      case 'AE':
        return 'الإمارات';
      case 'KW':
        return 'الكويت';
      case 'JO':
        return 'الأردن';
      case 'PS':
        return 'فلسطين';
      case 'YE':
        return 'اليمن';
      case 'SD':
        return 'السودان';
      case 'DZ':
        return 'الجزائر';
      case 'TN':
        return 'تونس';
      case 'IQ':
        return 'العراق';
      case 'OM':
        return 'عُمان';
      case 'QA':
        return 'قطر';
      case 'BH':
        return 'البحرين';
      case 'LB':
        return 'لبنان';
      case 'LY':
        return 'ليبيا';
      default:
        return code.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final display = _localizeCountry(nationality);
    if (display.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppColors.dividerColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Text(
        display,
        style: AppTextStyles.overline.copyWith(
          fontSize: 9.sp,
          color: AppColors.textSecondaryColor,
          fontWeight: FontWeight.w800,
          fontFamily: 'Cairo',
        ),
      ),
    );
  }
}

// ─── Online Badge ─────────────────────────────────────────────────────────────

class OnlineBadge extends StatelessWidget {
  final bool isOnline;

  const OnlineBadge({super.key, required this.isOnline});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: (isOnline ? AppColors.successColor : Colors.grey[600]!)
            .withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5.w,
            height: 5.w,
            decoration: BoxDecoration(
              color: isOnline ? AppColors.successColor : Colors.grey[600],
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 4.w),
          Text(
            isOnline ? 'متصل' : 'غير متصل',
            style: AppTextStyles.overline.copyWith(
              fontSize: 9.sp,
              color: isOnline ? AppColors.successColor : Colors.grey[700],
              fontWeight: FontWeight.w800,
              fontFamily: 'Cairo',
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Call Buttons ─────────────────────────────────────────────────────────────

class CallButtonsRow extends StatelessWidget {
  final TeacherModelPublic teacher;
  const CallButtonsRow({super.key, required this.teacher});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: CallButtonWidget(
            label: 'صوت',
            icon: Icons.mic_rounded,
            color: const Color(0xFF10B981), // Emerald
            onPressed: () {
              context.read<HomeCubit>().startCall(
                teacherId: teacher.id ?? 0,
                teacherName: teacher.name,
                teacherPhoto: teacher.photoUrl,
                isVideo: false,
              );
            },
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: CallButtonWidget(
            label: 'فيديو',
            icon: Icons.videocam_rounded,
            color: AppColors.primaryColor,
            onPressed: () {
              context.read<HomeCubit>().startCall(
                teacherId: teacher.id ?? 0,
                teacherName: teacher.name,
                teacherPhoto: teacher.photoUrl,
                isVideo: true,
              );
            },
          ),
        ),
      ],
    );
  }
}

class CallButtonWidget extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const CallButtonWidget({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 6.h),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: color.withValues(alpha: 0.15), width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 18.sp),
              SizedBox(width: 8.w),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Footer ───────────────────────────────────────────────────────────────────

class TeacherCardFooter extends StatelessWidget {
  final double rating;
  final TeacherModelPublic teacher;

  const TeacherCardFooter({
    super.key,
    required this.rating,
    required this.teacher,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      decoration: BoxDecoration(
        color: AppColors.dividerColor.withValues(alpha: 0.15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          RatingRow(teacher: teacher),
          BookButton(teacher: teacher),
        ],
      ),
    );
  }
}

class RatingRow extends StatelessWidget {
  final TeacherModelPublic teacher;

  const RatingRow({super.key, required this.teacher});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
          decoration: BoxDecoration(
            color: Colors.amber.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Row(
            children: [
              Icon(Icons.star_rounded, color: Colors.amber, size: 16.sp),
              SizedBox(width: 4.w),
              Text(
                teacher.rating?.toDouble().toStringAsFixed(1) ?? '0.0',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF92400E), // Amber-900
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 10.w),
        Container(width: 1, height: 14.h, color: AppColors.dividerColor),
        SizedBox(width: 10.w),
        Text(
          '${teacher.studentsCount ?? 0} طالب',
          style: TextStyle(
            fontSize: 11.sp,
            color: AppColors.textSecondaryColor,
            fontWeight: FontWeight.w600,
            fontFamily: 'Cairo',
          ),
        ),
      ],
    );
  }
}

class BookButton extends StatelessWidget {
  final TeacherModelPublic teacher;
  const BookButton({super.key, required this.teacher});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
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
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primaryColor, AppColors.greenLight],
            ),
            borderRadius: BorderRadius.circular(12.r),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryColor.withValues(alpha: 0.2),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Text(
                'حجز موعد',
                style: TextStyle(
                  fontSize: 11.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Cairo',
                ),
              ),
              SizedBox(width: 6.w),
              Icon(
                Icons.calendar_today_rounded,
                color: Colors.white,
                size: 13.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
