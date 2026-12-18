import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/booking/data/models/book_slot_response.dart';
import 'package:wrattel/features/booking/data/models/time_slot.dart';
import 'package:wrattel/features/booking/logic/booking_cubit.dart';
import 'package:wrattel/features/booking/logic/booking_state.dart';
import 'package:wrattel/features/teacher/ui/widgets/booking/calendar_skeleton.dart';
import 'package:wrattel/features/teacher/ui/widgets/booking/calendar_widget.dart';
import 'package:wrattel/features/teacher/ui/widgets/booking/time_slots_widget.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/routing/routes_name.dart';

class TeacherBookingsTab extends StatefulWidget {
  final int teacherId;
  final String teacherName;
  final String teacherAvatar;

  const TeacherBookingsTab({
    super.key,
    required this.teacherId,
    required this.teacherName,
    required this.teacherAvatar,
  });

  @override
  State<TeacherBookingsTab> createState() => _TeacherBookingsTabState();
}

class _TeacherBookingsTabState extends State<TeacherBookingsTab> {
  DateTime selectedDay = DateTime.now();
  DateTime focusedDay = DateTime.now();

  final Map<DateTime, List<TimeSlot>> slots = {};
  bool _isBookingSheetOpen = false;

  @override
  void initState() {
    super.initState();
    context.read<BookingCubit>().getTeacherAvailableSlots(
      teacherId: widget.teacherId,
    );
  }

  String _formatTime12(String time) {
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

  DateTime _normalize(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BookingCubit, BookingState>(
      listener: (context, state) {
        if (state is TeacherSlotsSuccess &&
            state.teacherId == widget.teacherId) {
          setState(() {
            slots.clear();
            state.calendar.forEach((key, value) {
              final date = _normalize(DateTime.parse(key));
              slots[date] = value
                  .map(
                    (e) => TimeSlot(
                      id: e.id ?? 0,
                      startTime: e.startTime ?? '',
                      endTime: e.endTime ?? '',
                      isBooked: e.isBooked == 1,
                    ),
                  )
                  .toList();
            });
          });
        } else if (state is BookSlotSuccess) {
          HapticFeedback.heavyImpact();
          if (_isBookingSheetOpen) {
            _isBookingSheetOpen = false;
            Navigator.pop(context); // Close the confirmation bottom sheet
          }
          _showBookingSuccessDialog(context, state.response);
          // Refresh slots to reflect the booked status
          context.read<BookingCubit>().getTeacherAvailableSlots(
            teacherId: widget.teacherId,
          );
        } else if (state is BookSlotError) {
          if (_isBookingSheetOpen) {
            _isBookingSheetOpen = false;
            Navigator.pop(context); // Close the confirmation bottom sheet
          }
          _showBookingErrorDialog(context, state.errorModel.getErrorMessage());
        } else if (state is TeacherSlotsError && slots.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.errorModel.getErrorMessage(),
                style: const TextStyle(fontFamily: 'Cairo', color: Colors.white),
              ),
              backgroundColor: AppColors.errorColor,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is TeacherSlotsLoading && slots.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: CalendarSkeleton(),
          );
        }

        if (state is TeacherSlotsError && slots.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 48.sp,
                    color: AppColors.errorColor,
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    state.errorModel.getErrorMessage(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 14.sp,
                      color: AppColors.textPrimaryColor,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  ElevatedButton(
                    onPressed: () => context
                        .read<BookingCubit>()
                        .getTeacherAvailableSlots(teacherId: widget.teacherId),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text(
                      'إعادة المحاولة',
                      style: TextStyle(fontFamily: 'Cairo'),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final selectedSlots = slots[_normalize(selectedDay)] ?? [];

        return SingleChildScrollView(
          child: Column(
            children: [
              // Calendar Skeleton or Widget
              state is TeacherSlotsLoading
                  ? const Padding(
                      padding: EdgeInsets.all(20),
                      child: CalendarSkeleton(),
                    )
                  : CalendarWidget(
                      focusedDay: focusedDay,
                      selectedDay: selectedDay,
                      slots: slots,
                      onDaySelected: (selected, focused) {
                        setState(() {
                          selectedDay = selected;
                          focusedDay = focused;
                        });
                      },
                      onPageChanged: (focused) {
                        setState(() {
                          focusedDay = focused;
                        });
                      },
                    ),

              SizedBox(height: 16.h),

              // TimeSlots Scrollable (shrinkWrap handles size)
              TimeSlotsWidget(
                slots: selectedSlots,
                onBookPressed: (slot) => _showBookingBottomSheet(context, slot),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showBookingBottomSheet(BuildContext context, TimeSlot slot) {
    _isBookingSheetOpen = true;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<BookingCubit>(),
        child: Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 12.h),
                Container(
                  width: 50.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
                SizedBox(height: 24.h),
                Text(
                  'تأكيد تفاصيل الحصة',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w900,
                    fontSize: 18.sp,
                    color: AppColors.textPrimaryColor,
                  ),
                ),
                SizedBox(height: 24.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    children: [
                      _buildInfoRow(
                        context,
                        Icons.person_outline_rounded,
                        'المعلم',
                        widget.teacherName,
                        avatar: widget.teacherAvatar,
                      ),
                      Divider(height: 32.h, color: Colors.grey[100]),
                      _buildInfoRow(
                        context,
                        Icons.calendar_today_rounded,
                        'التاريخ',
                        '${selectedDay.day} ${monthsArabic[selectedDay.month - 1]} ${selectedDay.year}',
                      ),
                      Divider(height: 32.h, color: Colors.grey[100]),
                      _buildInfoRow(
                        context,
                        Icons.access_time_rounded,
                        'الموعد',
                        'من ${_formatTime12(slot.startTime)} إلى ${_formatTime12(slot.endTime)}',
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 40.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Row(
                    children: [
                      Flexible(
                        flex: 2,
                        child: BlocBuilder<BookingCubit, BookingState>(
                          builder: (context, state) {
                            final isLoading = state is BookSlotLoading;
                            return SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: isLoading
                                    ? null
                                    : () => context
                                          .read<BookingCubit>()
                                          .bookSlot(slot.id),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryColor,
                                  padding: EdgeInsets.symmetric(vertical: 14.h),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                ),
                                child: isLoading
                                    ? SizedBox(
                                        height: 20.h,
                                        width: 20.h,
                                        child: const CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text(
                                        'إتمام الحجز الآن',
                                        style: TextStyle(
                                          fontFamily: 'Cairo',
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15.sp,
                                          color: Colors.white,
                                        ),
                                      ),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Flexible(
                        flex: 1,
                        child: SizedBox(
                          width: double.infinity,
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 14.h),
                            ),
                            child: Text(
                              'إلغاء',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontWeight: FontWeight.bold,
                                fontSize: 14.sp,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 70.h),
              ],
            ),
          ),
        ),
      ),
    ).whenComplete(() => _isBookingSheetOpen = false);
  }

  Widget _buildInfoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value, {
    String? avatar,
  }) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: AppColors.primaryColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Icon(icon, color: AppColors.primaryColor, size: 22.sp),
        ),
        SizedBox(width: 16.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                color: AppColors.textSecondaryColor,
                fontSize: 11.sp,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontFamily: 'Cairo',
                color: AppColors.textPrimaryColor,
                fontWeight: FontWeight.w800,
                fontSize: 14.sp,
              ),
            ),
          ],
        ),
        const Spacer(),
        if (avatar != null && avatar.isNotEmpty)
          CircleAvatar(
            radius: 18.r,
            backgroundImage: NetworkImage(avatar),
            backgroundColor: AppColors.primaryColor.withValues(alpha: 0.1),
          ),
      ],
    );
  }

  void _showBookingSuccessDialog(
    BuildContext context,
    BookSlotResponse response,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 30.w),
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 10.h),
                Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Container(
                    padding: EdgeInsets.all(15.w),
                    decoration: const BoxDecoration(
                      color: AppColors.primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 44.sp,
                    ),
                  ),
                ),
                SizedBox(height: 24.h),
                Text(
                  'تم تأكيد الحجز بنجاح!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w900,
                    fontSize: 20.sp,
                    color: AppColors.textPrimaryColor,
                  ),
                ),
                SizedBox(height: 16.h),
                Text(
                  'تم حجز موعدك مع ${widget.teacherName} بنجاح.\nتم خصم ${response.data?.booking?.deductedMinutes ?? 0} دقيقة من رصيدك.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14.sp,
                    color: AppColors.textSecondaryColor,
                    height: 1.6,
                  ),
                ),
                SizedBox(height: 32.h),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      elevation: 0,
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    child: Text(
                      'تم',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.w800,
                        fontSize: 15.sp,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, RoutesName.bookingHistoryScreen);
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                    ),
                    child: Text(
                      'عرض حجوزاتي',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.w800,
                        fontSize: 14.sp,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showBookingErrorDialog(BuildContext context, String message) {
    final lower = message.toLowerCase();
    final isBalanceError = message.contains('رصيد') ||
        message.contains('دقائق') ||
        message.contains('كاف') ||
        message.contains('باقة') ||
        lower.contains('balance') ||
        lower.contains('minute') ||
        lower.contains('insufficient') ||
        lower.contains('package');

    showDialog(
      context: context,
      builder: (dialogContext) => Center(
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 30.w),
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 8.h),
                Container(
                  padding: EdgeInsets.all(18.w),
                  decoration: BoxDecoration(
                    color: AppColors.errorColor.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Container(
                    padding: EdgeInsets.all(14.w),
                    decoration: const BoxDecoration(
                      color: AppColors.errorColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isBalanceError
                          ? Icons.account_balance_wallet_outlined
                          : Icons.error_outline_rounded,
                      color: Colors.white,
                      size: 38.sp,
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
                Text(
                  'تعذر إتمام الحجز',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w900,
                    fontSize: 19.sp,
                    color: AppColors.textPrimaryColor,
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 14.sp,
                    color: AppColors.textSecondaryColor,
                    height: 1.6,
                  ),
                ),
                SizedBox(height: 28.h),
                if (isBalanceError) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                        Navigator.pushNamed(context, RoutesName.packagesScreen);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                      ),
                      child: Text(
                        'عرض الباقات وشحن الرصيد',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.w800,
                          fontSize: 15.sp,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                      ),
                      child: Text(
                        'إغلاق',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.w800,
                          fontSize: 14.sp,
                          color: AppColors.textSecondaryColor,
                        ),
                      ),
                    ),
                  ),
                ] else
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        elevation: 0,
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                      ),
                      child: Text(
                        'حسناً',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.w800,
                          fontSize: 15.sp,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                SizedBox(height: 8.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  final List<String> monthsArabic = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];
}
