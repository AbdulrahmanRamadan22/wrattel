import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/home/data/models/available_sessions_response.dart';
import 'package:wrattel/features/home/logic/home_cubit.dart';
import '../../../../core/helpers/extensions.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';

class LiveMaqraCard extends StatelessWidget {
  final SessionModel session;
  const LiveMaqraCard({super.key, required this.session});

  @override
  Widget build(BuildContext context) {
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
              session.status == 'live'
                  ? Icons.play_arrow_rounded
                  : Icons.access_time_rounded,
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
                  session.title ?? 'مقرأة الفجر المباشرة',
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
                      session.teacherName ?? '',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondaryColor,
                      ),
                    ),
                    if (session.status == 'live') ...[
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
                  '${session.startAt.formatToTime} - ${session.startAt.formatToDate}',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondaryColor,
                    fontSize: 10.sp,
                  ),
                ),
              ],
            ),
          ),
          AppButton(
            buttonText: session.isJoinable == true ? 'انضم' : 'انتظر',
            onPressed: session.isJoinable == true
                ? () => context.read<HomeCubit>().joinSession(session.id!)
                : null,
            textStyle: AppTextStyles.buttonMedium.copyWith(
              color: session.isJoinable == true
                  ? AppColors.primaryColor
                  : AppColors.textSecondaryColor,
              height: 1,
            ),
            buttonWidth: 80.w,
            buttonHeight: 32.h,
            verticalPadding: 0,
            backgroundColor: session.isJoinable == true
                ? AppColors.iconOnPrimary
                : AppColors.borderColor,
            borderColor: AppColors.borderColor,
          ),
        ],
      ),
    );
  }
}
