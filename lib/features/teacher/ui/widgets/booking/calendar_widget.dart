import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:wrattel/features/booking/data/models/time_slot.dart';
import '../../../../../core/theme/app_colors.dart';

class CalendarWidget extends StatefulWidget {
  final DateTime focusedDay;
  final DateTime selectedDay;
  final Function(DateTime, DateTime) onDaySelected;
  final Function(DateTime) onPageChanged;
  final Map<DateTime, List<TimeSlot>> slots;

  const CalendarWidget({
    super.key,
    required this.focusedDay,
    required this.selectedDay,
    required this.onDaySelected,
    required this.onPageChanged,
    required this.slots,
  });

  @override
  State<CalendarWidget> createState() => _CalendarWidgetState();
}

class _CalendarWidgetState extends State<CalendarWidget> {
  DateTime _normalize(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  final List<String> monthsArabic = const [
    'يناير',
    'فبراير',
    'مارس',
    'إبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  bool _hasAvailable(DateTime day) =>
      (widget.slots[_normalize(day)] ?? []).any((s) => !s.isBooked);

  bool _isPastDay(DateTime day) =>
      _normalize(day).isBefore(_normalize(DateTime.now()));

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      // ✅ شيلنا الـ height الثابت وخلينا الـ widget يحدد حجمه بنفسه
      child: Column(
        mainAxisSize:
            MainAxisSize.min, // ✅ min عشان ياخد بس المساحة اللي محتاجها
        children: [
          _buildHeader(),
          SizedBox(height: 12.h),
          _buildCalendar(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _arrow(Icons.chevron_left_rounded, -1),
          GestureDetector(
            onTap: _openMonthYearPicker,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryColor,
                    AppColors.primaryColor.withValues(alpha: 0.8),
                  ],
                ),
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryColor.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                   Icon(Icons.calendar_month_rounded, color: Colors.white, size: 18.sp),
                  SizedBox(width: 8.w),
                  Text(
                    '${monthsArabic[widget.focusedDay.month - 1]} ${widget.focusedDay.year}',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 15.sp,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  SizedBox(width: 4.w),
                  const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white),
                ],
              ),
            ),
          ),
          _arrow(Icons.chevron_right_rounded, 1),
        ],
      ),
    );
  }

  Widget _arrow(IconData icon, int delta) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withValues(alpha: 0.1),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, color: AppColors.primaryColor, size: 22.sp),
        onPressed: () {
          final firstDay = DateTime(DateTime.now().year, 1, 1);
          final newDate = DateTime(
            widget.focusedDay.year,
            widget.focusedDay.month + delta,
          );
          
          if (newDate.isBefore(firstDay) && delta < 0) return;
          
          widget.onPageChanged(newDate);
        },
      ),
    );
  }

  Widget _buildCalendar() {
    final firstDay = DateTime(DateTime.now().year, 1, 1);
    return TableCalendar(
      key: ValueKey(widget.slots.hashCode),
      firstDay: firstDay,
      lastDay: DateTime(2035),
      focusedDay: widget.focusedDay.isBefore(firstDay) ? firstDay : widget.focusedDay,
      selectedDayPredicate: (d) => isSameDay(d, widget.selectedDay),
      onDaySelected: (s, f) {
        if (_isPastDay(s)) return;
        widget.onDaySelected(s, f);
      },
      onPageChanged: widget.onPageChanged,
      availableGestures: AvailableGestures.horizontalSwipe,
      pageAnimationEnabled: true,
      pageAnimationDuration: const Duration(milliseconds: 250),
      sixWeekMonthsEnforced: false,
      headerVisible: false,
      locale: 'ar',
      startingDayOfWeek: StartingDayOfWeek.saturday,
      enabledDayPredicate: (day) => !_isPastDay(day),
      rowHeight: 44.h,
      daysOfWeekHeight: 32.h,
      daysOfWeekStyle: DaysOfWeekStyle(
        weekdayStyle: TextStyle(
          color: AppColors.textSecondaryColor,
          fontWeight: FontWeight.bold,
          fontSize: 11.sp,
          fontFamily: 'Cairo',
        ),
        weekendStyle: TextStyle(
          color: AppColors.errorColor,
          fontWeight: FontWeight.bold,
          fontSize: 11.sp,
          fontFamily: 'Cairo',
        ),
      ),
      calendarBuilders: CalendarBuilders(
        markerBuilder: (_, day, __) {
          if (!_hasAvailable(day)) return const SizedBox();
          return Positioned(
            bottom: 6,
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.redAccent,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.redAccent.withValues(alpha: 0.5),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          );
        },
        todayBuilder: (_, day, __) => _dayUI(day, isToday: true),
        selectedBuilder: (_, day, __) => TweenAnimationBuilder(
          duration: const Duration(milliseconds: 200),
          tween: Tween(begin: 0.9, end: 1.0),
          builder: (_, value, child) => Transform.scale(
            scale: value,
            child: _dayUI(day, isSelected: true),
          ),
        ),
        disabledBuilder: (_, day, __) => Container(
          margin: const EdgeInsets.all(4),
          alignment: Alignment.center,
          child: Text(
            '${day.day}',
            style: TextStyle(color: Colors.grey[300], fontSize: 12.sp),
          ),
        ),
      ),
    );
  }

  Widget _dayUI(DateTime day, {bool isToday = false, bool isSelected = false}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: EdgeInsets.all(5.w),
      decoration: BoxDecoration(
        gradient: isSelected
            ? LinearGradient(
                colors: [
                  AppColors.primaryColor,
                  AppColors.primaryColor.withValues(alpha: 0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : isToday
                ? LinearGradient(
                    colors: [
                      AppColors.primaryColor.withValues(alpha: 0.15),
                      AppColors.primaryColor.withValues(alpha: 0.05),
                    ],
                  )
                : null,
        shape: BoxShape.circle,
        border: isToday && !isSelected
            ? Border.all(color: AppColors.primaryColor.withValues(alpha: 0.5), width: 1.5)
            : null,
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: AppColors.primaryColor.withValues(alpha: 0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      alignment: Alignment.center,
      child: Text(
        '${day.day}',
        style: TextStyle(
          color: isSelected
              ? Colors.white
              : isToday
                  ? AppColors.primaryColor
                  : AppColors.textPrimaryColor,
          fontWeight: isSelected || isToday ? FontWeight.w900 : FontWeight.w600,
          fontSize: 12.sp,
          fontFamily: 'Cairo',
        ),
      ),
    );
  }

  void _openMonthYearPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        height: 0.75.sh,
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(36.r)),
        ),
        child: Column(
          children: [
            Container(
              width: 50.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              'اختر الشهر والسنة',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.w900,
                fontSize: 18.sp,
                color: AppColors.textPrimaryColor,
              ),
            ),
            SizedBox(height: 24.h),
            Expanded(
              child: Row(
                children: [
                  // Months Grid
                  Expanded(
                    flex: 2,
                    child: GridView.builder(
                      shrinkWrap: true,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 2.2,
                        crossAxisSpacing: 10.w,
                        mainAxisSpacing: 10.h,
                      ),
                      itemCount: 12,
                      itemBuilder: (_, i) {
                        final isSelected = i + 1 == widget.focusedDay.month;
                        return GestureDetector(
                          onTap: () {
                            widget.onPageChanged(
                              DateTime(widget.focusedDay.year, i + 1),
                            );
                            Navigator.pop(context);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primaryColor : Colors.grey[50],
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                color: isSelected ? AppColors.primaryColor : Colors.grey[200]!,
                              ),
                            ),
                            child: Text(
                              monthsArabic[i],
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                fontSize: 13.sp,
                                color: isSelected ? Colors.white : AppColors.textPrimaryColor,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(width: 16.w),
                  // Years Column
                  VerticalDivider(width: 1, color: Colors.grey[100]),
                  SizedBox(width: 16.w),
                  Expanded(
                    flex: 1,
                    child: ListView.builder(
                      itemCount: 10,
                      itemBuilder: (_, i) {
                        final year = DateTime.now().year + i;
                        final isSelected = year == widget.focusedDay.year;
                        return GestureDetector(
                          onTap: () {
                            widget.onPageChanged(
                              DateTime(year, widget.focusedDay.month),
                            );
                            Navigator.pop(context);
                          },
                          child: Container(
                            margin: EdgeInsets.only(bottom: 8.h),
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primaryColor.withValues(alpha: 0.1) : Colors.transparent,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Text(
                              '$year',
                              style: TextStyle(
                                fontFamily: 'Cairo',
                                fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                                fontSize: 14.sp,
                                color: isSelected ? AppColors.primaryColor : AppColors.textSecondaryColor,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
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
