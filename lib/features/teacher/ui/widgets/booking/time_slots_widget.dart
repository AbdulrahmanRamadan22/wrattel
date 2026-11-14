import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../booking/data/models/time_slot.dart';

class TimeSlotsWidget extends StatelessWidget {
  final List<TimeSlot> slots;
  final Function(TimeSlot)? onBookPressed;

  const TimeSlotsWidget({
    super.key,
    required this.slots,
    this.onBookPressed,
  });

  String _formatTime(String time) {
    if (time.isEmpty) return '';
    try {
      final parts = time.split(':');
      if (parts.length >= 2) {
        int hour = int.parse(parts[0]);
        final minute = parts[1];
        final period = hour >= 12 ? 'م' : 'ص';
        hour = hour % 12;
        if (hour == 0) hour = 12;
        return '$hour:$minute $period';
      }
    } catch (_) {}
    if (time.length >= 5) {
      return time.substring(0, 5);
    }
    return time;
  }

  @override
  Widget build(BuildContext context) {
    if (slots.isEmpty) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 40.h),
        margin: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: AppColors.borderColor, width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_note_rounded, size: 48.sp, color: Colors.grey[200]),
            SizedBox(height: 12.h),
            Text(
              "لا توجد مواعيد متاحة لهذا اليوم",
              style: TextStyle(
                color: AppColors.textSecondaryColor,
                fontSize: 14.sp,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColors.borderColor, width: 1.5),
      ),
      padding: EdgeInsets.all(16.w),
      margin: EdgeInsets.symmetric(vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.access_time_filled_rounded,
                  color: AppColors.primaryColor, size: 20.sp),
              SizedBox(width: 8.w),
              Text(
                "المواعيد المتاحة",
                style: TextStyle(
                  color: AppColors.textPrimaryColor,
                  fontWeight: FontWeight.w900,
                  fontSize: 15.sp,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          GridView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: slots.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              childAspectRatio: 1.6,
            ),
            itemBuilder: (_, i) {
              final slot = slots[i];
              final bool isAvailable = !slot.isBooked;

              return Container(
                decoration: BoxDecoration(
                  color: isAvailable ? Colors.white : Colors.grey[50],
                  borderRadius: BorderRadius.circular(18.r),
                  border: Border.all(
                    color: isAvailable
                        ? AppColors.primaryColor.withValues(alpha: 0.15)
                        : Colors.grey[200]!,
                    width: 1.5,
                  ),
                  boxShadow: isAvailable ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ] : null,
                ),
                child: Padding(
                  padding: EdgeInsets.all(10.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.timer_outlined,
                            size: 13.sp,
                            color: isAvailable ? AppColors.primaryColor : Colors.grey,
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            "${_formatTime(slot.startTime)} - ${_formatTime(slot.endTime)}",
                            style: TextStyle(
                              color: isAvailable
                                  ? AppColors.textPrimaryColor
                                  : Colors.grey,
                              fontWeight: FontWeight.w800,
                              fontSize: 12.sp,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      if (isAvailable)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => onBookPressed?.call(slot),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryColor,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: EdgeInsets.symmetric(vertical: 4.h),
                              minimumSize: Size(0, 30.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                            ),
                            child: Text(
                              "حجز",
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontWeight: FontWeight.w800,
                                fontSize: 11.sp,
                              ),
                            ),
                          ),
                        )
                      else
                        Text(
                          "محجوز",
                          style: TextStyle(
                            color: Colors.grey,
                            fontFamily: 'Cairo',
                            fontSize: 10.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}