import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../../booking/data/models/booking_response.dart';
import '../../../../core/routing/routes_name.dart';

class NextSessionCard extends StatelessWidget {
  const NextSessionCard({
    super.key,
    this.session,
    this.onJoin,
    this.isLoading = false,
    this.isJoining = false,
  });

  final BookingModel? session;
  final VoidCallback? onJoin;
  final bool isLoading;
  final bool isJoining;

  @override
  Widget build(BuildContext context) {
    if (!isLoading && session == null) return const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppShimmer(
          isLoading: isLoading,
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: AppColors.primaryColorDark,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: InkWell(
              onTap: () {
                if (session?.bookingId != null) {
                  Navigator.pushNamed(
                    context,
                    RoutesName.teacherProfileScreen,
                    arguments: {
                      'teacherId': session!.teacher?.id,
                      'initialTabIndex': 0,
                    },
                  );
                }
              },
              borderRadius: BorderRadius.circular(12.r),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Text(
                                'جلستك القادمة',
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Icon(
                                Icons.calendar_month_outlined,
                                size: 10.sp,
                                color: Colors.white.withValues(alpha: 0.6),
                              ),
                              SizedBox(width: 4.w),
                              Flexible(
                                child: Text(
                                  _formatDateTime(
                                      session?.slotDetails?.date, session?.slotDetails?.startTime),
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: Colors.white.withValues(alpha: 0.8),
                                    fontSize: 10.sp,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            session?.teacher?.name ?? '',
                            style: AppTextStyles.labelMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15.sp,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 8.w),
                    AppButton(
                      buttonText: 'دخول الآن',
                      isLoading: isJoining,
                      onPressed: (!isJoining && (session?.callDetails?.canJoin ?? false))
                          ? onJoin
                          : null,
                      backgroundColor: (session?.callDetails?.canJoin ?? false)
                          ? Colors.white
                          : Colors.grey.withValues(alpha: 0.3),
                      borderColor: Colors.transparent,
                      borderRadius: 12.r,
                      buttonWidth: 90.w,
                      buttonHeight: 38.h,
                      verticalPadding: 0,
                      textStyle: AppTextStyles.buttonMedium.copyWith(
                        color: (session?.callDetails?.canJoin ?? false)
                            ? AppColors.primaryColor
                            : Colors.white38,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // ── رسالة "جاري الدخول" ──────────────────────────────────────────────
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SizeTransition(sizeFactor: animation, child: child),
          ),
          child: isJoining
              ? Padding(
                  key: const ValueKey('joining_msg'),
                  padding: EdgeInsets.only(bottom: 6.h, left: 16.w, right: 16.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 11.w,
                        height: 11.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.5,
                          color: AppColors.primaryColor,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        'جارٍ تجهيز الغرفة، انتظر لحظة...',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.primaryColor,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(key: ValueKey('empty')),
        ),
      ],
    );
  }

  String _formatDateTime(String? date, String? time) {
    if (date == null || time == null) return '';
    try {
      // Input usually: 2026-03-07 and 04:30:00
      final dateTime = DateTime.parse('$date $time');
      final now = DateTime.now();

      final tomorrow = now.add(const Duration(days: 1));
      String dayStr;
      if (dateTime.year == now.year &&
          dateTime.month == now.month &&
          dateTime.day == now.day) {
        dayStr = 'اليوم';
      } else if (dateTime.year == tomorrow.year &&
          dateTime.month == tomorrow.month &&
          dateTime.day == tomorrow.day) {
        dayStr = 'غداً';
      } else {
        dayStr = '${dateTime.day}/${dateTime.month}/${dateTime.year}';
      }

      // Format time safely
      final hour = dateTime.hour > 12 ? dateTime.hour - 12 : (dateTime.hour == 0 ? 12 : dateTime.hour);
      final period = dateTime.hour >= 12 ? 'م' : 'ص';
      final minute = dateTime.minute.toString().padLeft(2, '0');

      return '$dayStr في $hour:$minute $period';
    } catch (e) {
      return '$date $time';
    }
  }
}
