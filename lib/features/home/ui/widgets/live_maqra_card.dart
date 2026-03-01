import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/home/data/models/available_sessions_response.dart';
import 'package:wrattel/features/home/logic/home_cubit.dart';
import '../../../../core/helpers/extensions.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';

import '../../logic/home_state.dart';
import '../../../../core/widgets/app_shimmer.dart';
 
class LiveMaqraCard extends StatelessWidget {
  const LiveMaqraCard({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();
    final sessions = cubit.sessions;

    if (sessions.isEmpty && cubit.state is! GetAvailableSessionsLoading) {
      return const SizedBox.shrink();
    }

    final displaySession = sessions.isEmpty
        ? SessionModel(
            id: 0,
            title: 'مقرأة الفجر المباشرة',
            teacherName: 'الشيخ منصور علي',
            status: 'live',
            startAt: DateTime.now().toIso8601String(),
            isJoinable: false,
          )
        : sessions.first;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: AppColors.lightYellow.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.warningLight, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.h,
            decoration: BoxDecoration(
              color: AppColors.textPrimaryColor,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              displaySession.status == 'live' ? Icons.play_arrow_rounded : Icons.access_time_rounded,
              color: Colors.white,
              size: 24.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displaySession.title ?? 'مقرأة الفجر المباشرة',
                  style: AppTextStyles.labelMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Text(
                      displaySession.teacherName ?? '',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondaryColor,
                      ),
                    ),
                    if (displaySession.status == 'live') ...[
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
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  '${displaySession.startAt.formatToTime} - ${displaySession.startAt.formatToDate}',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondaryColor,
                    fontSize: 10.sp,
                  ),
                ),
              ],
            ),
          ),
          AppButton(
            buttonText: displaySession.isJoinable == true ? 'انضم' : 'انتظر',
            onPressed: displaySession.isJoinable == true
                ? () => context.read<HomeCubit>().joinSession(displaySession.id!)
                : null,
            textStyle: AppTextStyles.buttonMedium.copyWith(
              color: displaySession.isJoinable == true ? AppColors.primaryColor : AppColors.textSecondaryColor,
              height: 1,
            ),
            buttonWidth: 80.w,
            buttonHeight: 32.h,
            verticalPadding: 0,
            backgroundColor: displaySession.isJoinable == true ? AppColors.iconOnPrimary : AppColors.borderColor,
            borderColor: AppColors.borderColor,
          ),
        ],
      ),
    );
  }
}
