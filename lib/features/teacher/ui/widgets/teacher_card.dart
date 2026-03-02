import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/teacher/data/models/teachers_response.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/routing/routes_name.dart';
import '../../../home/logic/home_cubit.dart';
import '../../logic/teacher_cubit.dart';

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
            'teacher': teacher,
            'cubit': context.read<TeacherCubit>(),
            'initialTabIndex': 0,
          },
        );
      },
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: AppColors.surfaceColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.borderColor, width: 1.2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14808080),
              blurRadius: 20,
              offset: Offset(0, 8),
              spreadRadius: 2,
            ),
            BoxShadow(
              color: Color(0x0D808080),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            TeacherCardHeader(
              teacher: teacher,
              isFavorite: isFavorite,
              onFavoriteToggle: onFavoriteToggle,
            ),
            SizedBox(height: 12.h),
            CallButtonsRow(teacher: teacher),
            SizedBox(height: 12.h),
            TeacherCardFooter(
              rating: 4.8, // Default or real if available
              teacher: teacher,
            ),
          ],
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
            isOnline: teacher.isOnline ?? false),
        SizedBox(width: 10.w),
        Expanded(
          child: TeacherInfo(teacher: teacher),
        ),
        GestureDetector(
          onTap: onFavoriteToggle,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: EdgeInsets.all(4.w),
            child: Icon(
              isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFavorite ? AppColors.errorColor : AppColors.iconSecondary,
              size: 20.sp,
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
          width: 48.w,
          height: 48.w,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            image: DecorationImage(
              image: NetworkImage(imageUrl),
              fit: BoxFit.cover,
            ),
          ),
        ),
        if (isOnline)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 11.w,
              height: 11.w,
              decoration: BoxDecoration(
                color: AppColors.successColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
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

  const TeacherInfo({
    super.key,
    required this.teacher,
  });

  @override
  Widget build(BuildContext context) {
    String specialty = teacher.specialties != null && teacher.specialties!.isNotEmpty
        ? teacher.specialties!.first.name ?? ''
        : '';
    bool isOnline = teacher.isOnline ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                teacher.name ?? '',
                style: AppTextStyles.labelMedium.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            SizedBox(width: 4.w),
            NationalityBadge(nationality: teacher.country ?? ''),
          ],
        ),
        SizedBox(height: 2.h),
        Text(
          specialty,
          style: AppTextStyles.bodySmall.copyWith(fontSize: 10.sp),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: 1.h),
        Text(
          isOnline ? 'متصل الآن' : 'غير متصل حالياً',
          style: AppTextStyles.overline.copyWith(
            fontSize: 9.sp,
            letterSpacing: 0,
            color: isOnline
                ? AppColors.successColor
                : AppColors.textSecondaryColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// ─── Nationality Badge ────────────────────────────────────────────────────────

class NationalityBadge extends StatelessWidget {
  final String nationality;

  const NationalityBadge({super.key, required this.nationality});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Text(
        nationality,
        style: AppTextStyles.overline.copyWith(
          fontSize: 8.sp,
          color: AppColors.primaryColor,
          fontWeight: FontWeight.bold,
          letterSpacing: 0,
        ),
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
            label: 'اتصال مرئي',
            icon: Icons.videocam_outlined,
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
        SizedBox(width: 8.w),
        Expanded(
          child: CallButtonWidget(
            label: 'اتصال صوتي',
            icon: Icons.phone_outlined,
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
      ],
    );
  }
}

class CallButtonWidget extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const CallButtonWidget({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 6.h),
        decoration: BoxDecoration(
          color: AppColors.lightMint,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(
                fontSize: 10.sp,
                color: AppColors.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(width: 5.w),
            Icon(icon, color: AppColors.primaryColor, size: 15.sp),
          ],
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        RatingRow(rating: rating),
        BookButton(teacher: teacher),
      ],
    );
  }
}

class RatingRow extends StatelessWidget {
  final double rating;

  const RatingRow({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.star_rounded, color: AppColors.accentColor, size: 15.sp),
        SizedBox(width: 3.w),
        Text(
          rating.toStringAsFixed(1),
          style: AppTextStyles.labelSmall.copyWith(
            fontSize: 11.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimaryColor,
          ),
        ),
        Container(
          margin: EdgeInsets.symmetric(horizontal: 6.w),
          height: 10.h,
          width: 1,
          color: AppColors.dividerColor,
        ),
        Text(
          '120 طالب',
          style: AppTextStyles.bodySmall.copyWith(fontSize: 10.sp),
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
    return InkWell(
      onTap: () {
        Navigator.pushNamed(
          context,
          RoutesName.teacherProfileScreen,
          arguments: {
            'teacher': teacher,
            'cubit': context.read<TeacherCubit>(),
            'initialTabIndex': 1,
          },
        );
      },
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: AppColors.primaryColor,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          children: [
            Text(
              'حجز موعد',
              style: AppTextStyles.buttonSmall.copyWith(fontSize: 10.sp),
            ),
            SizedBox(width: 4.w),
            Icon(
              Icons.calendar_today_outlined,
              color: AppColors.iconOnPrimary,
              size: 13.sp,
            ),
          ],
        ),
      ),
    );
  }
}
