import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/features/booking/data/models/time_slot.dart';
import 'package:wrattel/features/booking/logic/booking_cubit.dart';
import 'package:wrattel/features/booking/logic/booking_state.dart';
import 'package:wrattel/features/teacher/data/models/teachers_response.dart';
import 'package:wrattel/features/teacher/logic/teacher_cubit.dart';

class TeacherBookingsTab extends StatefulWidget {
  final int teacherId;
  const TeacherBookingsTab({super.key, required this.teacherId});

  @override
  State<TeacherBookingsTab> createState() => _TeacherBookingsTabState();
}

class _TeacherBookingsTabState extends State<TeacherBookingsTab> {
  late DateTime _selectedDay;
  late DateTime _focusedDay;
  final Map<DateTime, List<TimeSlot>> _availableSlots = {};
  bool _isFirstSlotsLoad = true;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDay = DateTime(now.year, now.month, now.day);
    _focusedDay = _selectedDay;

    final currentState = context.read<BookingCubit>().state;
    if (currentState is TeacherSlotsSuccess &&
        currentState.teacherId == widget.teacherId &&
        _availableSlots.isEmpty) {
      _handleSlotsSuccess(currentState);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchSlots());
  }

  void _fetchSlots() {
    context.read<BookingCubit>().getTeacherAvailableSlots(
      teacherId: widget.teacherId,
    );
  }

  DateTime _normalizeDate(DateTime date) {
    return DateTime.utc(date.year, date.month, date.day);
  }

  List<TimeSlot> _slotsForDay(DateTime day) {
    return _availableSlots[_normalizeDate(day)] ?? [];
  }

  List<TimeSlot> _availableSlotsForDay(DateTime day) {
    return _slotsForDay(day).where((s) => !s.isBooked).toList();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BookingCubit, BookingState>(
      listener: (context, state) {
        if (state is TeacherSlotsSuccess &&
            state.teacherId == widget.teacherId) {
          _handleSlotsSuccess(state);
        } else if (state is BookSlotSuccess) {
          _handleBookingSuccess(context, state);
        } else if (state is BookingError) {
          _handleBookingError(context, state);
        }
      },
      builder: (context, state) {
        return _buildContent(state);
      },
    );
  }

  void _handleSlotsSuccess(TeacherSlotsSuccess state) {
    bool newlyPopulated = false;
    final updatedSlots = <DateTime, List<TimeSlot>>{};

    state.calendar.forEach((dateStr, rawSlots) {
      try {
        final parsed = DateTime.parse(dateStr);
        final normalizedDate = _normalizeDate(parsed);
        final mappedSlots = rawSlots
            .map(
              (s) => TimeSlot(
                id: s.id ?? 0,
                startTime: s.startTime ?? '',
                endTime: s.endTime ?? '',
                isBooked: s.isBooked == 1,
              ),
            )
            .toList();
        updatedSlots[normalizedDate] = mappedSlots;
      } catch (e) {
        // ignore
      }
    });

    if (mounted) {
      setState(() {
        _availableSlots.clear();
        _availableSlots.addAll(updatedSlots);
        newlyPopulated = true;

        if (_isFirstSlotsLoad) {
          _isFirstSlotsLoad = false;
          final todayNormalized = _normalizeDate(DateTime.now());
          _selectedDay = todayNormalized;
          _focusedDay = todayNormalized;
        }
      });
    }

    if (newlyPopulated && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    }
  }

  void _handleBookingSuccess(BuildContext context, BookSlotSuccess state) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
    _showBookingSuccessDialog(
      context,
      state.response.message ?? 'تم الحجز بنجاح',
    );
    _fetchSlots();
  }

  void _handleBookingError(BuildContext context, BookingError state) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          state.errorModel.getErrorMessage(),
          style: const TextStyle(fontFamily: 'Cairo', color: Colors.white),
        ),
        backgroundColor: Colors.red,
      ),
    );
  }

  Widget _buildContent(BookingState state) {
    return SingleChildScrollView(
      key: const PageStorageKey('bookings_tab'),
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 4.h),
          _buildCalendar(),
          SizedBox(height: 24.h),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: _buildSlotsList(state),
          ),
        ],
      ),
    );
  }

  Widget _buildSlotsList(BookingState state) {
    if (state is TeacherSlotsLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 40.h),
        child: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
            strokeWidth: 2,
          ),
        ),
      );
    }

    final slots = _slotsForDay(_selectedDay);

    if (slots.isEmpty) {
      return _buildNoSlotsState();
    }

    return _buildTimeSlots(slots);
  }

  Widget _buildNoSlotsState() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 36.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.event_busy_rounded, size: 52.sp, color: Colors.grey[300]),
          SizedBox(height: 14.h),
          Text(
            'لا توجد مواعيد متاحة',
            style: TextStyle(
              color: AppColors.textPrimaryColor,
              fontSize: 15.sp,
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            'اختر يوماً آخر للاطلاع على مواعيد مختلفة',
            style: TextStyle(
              color: AppColors.textSecondaryColor,
              fontSize: 12.sp,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildCustomCalendarHeader(),
          SizedBox(height: 12.h),
          TableCalendar<TimeSlot>(
            firstDay: DateTime(2026, 1, 1),
            lastDay: DateTime(2030, 12, 31),
            focusedDay: _focusedDay,
            currentDay: _normalizeDate(DateTime.now()),
            eventLoader: (day) {
              return _availableSlots[_normalizeDate(day)]
                      ?.where((s) => !s.isBooked)
                      .toList() ??
                  [];
            },
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onPageChanged: (focusedDay) {
              setState(() => _focusedDay = focusedDay);
            },
            locale: 'ar',
            calendarFormat: CalendarFormat.month,
            startingDayOfWeek: StartingDayOfWeek.saturday,
            rowHeight: 42.h,
            daysOfWeekHeight: 22.h,
            headerVisible: false,
            availableGestures: AvailableGestures.horizontalSwipe,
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
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: AppColors.primaryColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primaryColor.withValues(alpha: 0.4),
                  width: 1,
                ),
              ),
              selectedDecoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryColor, AppColors.greenLight],
                ),
                shape: BoxShape.circle,
              ),
              markerDecoration: const BoxDecoration(
                color: AppColors.errorColor,
                shape: BoxShape.circle,
              ),
              markersMaxCount: 1,
              markersAlignment: Alignment.bottomCenter,
              markersOffset: const PositionedOffset(bottom: 2),
              defaultTextStyle: TextStyle(
                color: AppColors.textPrimaryColor,
                fontFamily: 'Cairo',
                fontSize: 12.sp,
              ),
              weekendTextStyle: TextStyle(
                color: AppColors.errorColor,
                fontFamily: 'Cairo',
                fontSize: 12.sp,
              ),
              selectedTextStyle: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
                fontSize: 12.sp,
              ),
              todayTextStyle: TextStyle(
                color: AppColors.primaryColor,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
                fontSize: 12.sp,
              ),
              cellMargin: EdgeInsets.all(2.w),
              cellPadding: EdgeInsets.all(2.w),
              outsideTextStyle: TextStyle(
                color: Colors.grey[300],
                fontFamily: 'Cairo',
                fontSize: 12.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomCalendarHeader() {
    const monthNames = [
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

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          icon: Icon(
            Icons.chevron_left_rounded,
            color: AppColors.primaryColor,
            size: 24.sp,
          ),
          onPressed: () {
            setState(() {
              _focusedDay = DateTime(
                _focusedDay.year,
                _focusedDay.month - 1,
                1,
              );
            });
          },
        ),
        Expanded(
          child: GestureDetector(
            onTap: _showMonthYearPicker,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryColor.withValues(alpha: 0.1),
                    AppColors.greenLight.withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: AppColors.primaryColor.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${monthNames[_focusedDay.month - 1]} ${_focusedDay.year}',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryColor,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Icon(
                    Icons.calendar_month_rounded,
                    color: AppColors.primaryColor,
                    size: 18.sp,
                  ),
                ],
              ),
            ),
          ),
        ),
        IconButton(
          icon: Icon(
            Icons.chevron_right_rounded,
            color: AppColors.primaryColor,
            size: 24.sp,
          ),
          onPressed: () {
            setState(() {
              _focusedDay = DateTime(
                _focusedDay.year,
                _focusedDay.month + 1,
                1,
              );
            });
          },
        ),
      ],
    );
  }

  void _showMonthYearPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.6,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24.r),
              topRight: Radius.circular(24.r),
            ),
          ),
          child: Column(
            children: [
              SizedBox(height: 12.h),
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'اختر الشهر والسنة',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimaryColor,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: Colors.grey[600]),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Divider(color: Colors.grey[200]),
              Expanded(
                child: Row(
                  children: [
                    Expanded(child: _buildMonthsList()),
                    Container(width: 1, color: Colors.grey[200]),
                    Expanded(child: _buildYearsList()),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMonthsList() {
    const monthNames = [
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

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: 12,
      itemBuilder: (context, index) {
        final isSelected = _focusedDay.month == index + 1;
        return GestureDetector(
          onTap: () {
            setState(() {
              _focusedDay = DateTime(_focusedDay.year, index + 1, 1);
            });
            Navigator.pop(context);
          },
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
            padding: EdgeInsets.symmetric(vertical: 12.h),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? const LinearGradient(
                      colors: [AppColors.primaryColor, AppColors.greenLight],
                    )
                  : null,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Center(
              child: Text(
                monthNames[index],
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: isSelected ? Colors.white : AppColors.textPrimaryColor,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildYearsList() {
    final currentYear = DateTime.now().year;
    final years = List.generate(5, (i) => currentYear + i);

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: years.length,
      itemBuilder: (context, index) {
        final year = years[index];
        final isSelected = _focusedDay.year == year;
        return GestureDetector(
          onTap: () {
            setState(() {
              _focusedDay = DateTime(year, _focusedDay.month, 1);
            });
            Navigator.pop(context);
          },
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
            padding: EdgeInsets.symmetric(vertical: 12.h),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? const LinearGradient(
                      colors: [AppColors.primaryColor, AppColors.greenLight],
                    )
                  : null,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Center(
              child: Text(
                year.toString(),
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: isSelected ? Colors.white : AppColors.textPrimaryColor,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTimeSlots(List<TimeSlot> slots) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.access_time_rounded,
                  color: AppColors.primaryColor,
                  size: 18.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                'المواعيد المتاحة',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimaryColor,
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
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.7,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
            ),
            itemCount: slots.length,
            itemBuilder: (context, index) =>
                _buildPremiumTimeSlotCard(slots[index]),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumTimeSlotCard(TimeSlot slot) {
    final isBooked = slot.isBooked;
    final fullTimeRange =
        'من ${_formatTime(slot.startTime)} إلى ${_formatTime(slot.endTime)}';

    return InkWell(
      onTap: isBooked
          ? null
          : () {
              final state = context.read<TeacherCubit>().state;
              if (state is GetTeacherProfileSuccess) {
                _showBookingConfirmation(slot, state.teacher);
              }
            },
      borderRadius: BorderRadius.circular(24.r),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: isBooked ? Colors.grey[50] : Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isBooked
                ? Colors.grey[200]!
                : AppColors.primaryColor.withValues(alpha: 0.1),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isBooked
                        ? Icons.lock_outline_rounded
                        : Icons.schedule_rounded,
                    color: isBooked ? Colors.grey[400] : AppColors.primaryColor,
                    size: 14.sp,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    fullTimeRange,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w900,
                      color: isBooked
                          ? Colors.grey[400]
                          : AppColors.textPrimaryColor,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 10.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                gradient: isBooked
                    ? null
                    : const LinearGradient(
                        colors: [AppColors.primaryColor, AppColors.greenLight],
                      ),
                color: isBooked ? Colors.grey[200] : null,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                isBooked ? 'محجوز' : 'احجز الآن',
                style: TextStyle(
                  color: isBooked ? Colors.grey[500] : Colors.white,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBookingConfirmation(TimeSlot slot, TeacherModelPublic teacher) {
    final bookingCubit = context.read<BookingCubit>();
    final fullTimeRange =
        'من ${_formatTime(slot.startTime)} إلى ${_formatTime(slot.endTime)}';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return BlocProvider.value(
          value: bookingCubit,
          child: Container(
            padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 32.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(32.r),
                topRight: Radius.circular(32.r),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
                SizedBox(height: 24.h),
                Text(
                  'تأكيد الحجز',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimaryColor,
                    fontFamily: 'Cairo',
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'هل تود تأكيد حجز موعد مع ${teacher.name}؟',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.textSecondaryColor,
                    fontFamily: 'Cairo',
                  ),
                ),
                SizedBox(height: 24.h),
                Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: Colors.grey[200]!),
                  ),
                  child: Column(
                    children: [
                      _buildConfirmationRow(
                        Icons.calendar_today_rounded,
                        'اليوم',
                        '${_selectedDay.year}-${_selectedDay.month}-${_selectedDay.day}',
                      ),
                      Divider(height: 24.h, color: Colors.grey[200]),
                      _buildConfirmationRow(
                        Icons.schedule_rounded,
                        'الوقت',
                        fullTimeRange,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          'إلغاء',
                          style: TextStyle(
                            color: AppColors.textSecondaryColor,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      flex: 2,
                      child: BlocBuilder<BookingCubit, BookingState>(
                        builder: (context, state) {
                          final isLoading = state is BookSlotLoading;
                          return ElevatedButton(
                            onPressed: isLoading
                                ? null
                                : () => bookingCubit.bookSlot(slot.id),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryColor,
                              foregroundColor: Colors.white,
                              minimumSize: Size(double.infinity, 54.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                            ),
                            child: isLoading
                                ? SizedBox(
                                    width: 24.w,
                                    height: 24.w,
                                    child: const CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    'تأكيد الحجز',
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Cairo',
                                    ),
                                  ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildConfirmationRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primaryColor, size: 20.sp),
        SizedBox(width: 12.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            color: AppColors.textSecondaryColor,
            fontFamily: 'Cairo',
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimaryColor,
            fontFamily: 'Cairo',
          ),
        ),
      ],
    );
  }

  void _showBookingSuccessDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: AppColors.primaryColor,
                size: 64.sp,
              ),
              SizedBox(height: 16.h),
              Text(
                'تم الحجز بنجاح!',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryColor,
                  fontFamily: 'Cairo',
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.textSecondaryColor,
                  fontFamily: 'Cairo',
                ),
              ),
              SizedBox(height: 24.h),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: Size(double.infinity, 50.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: const Text(
                  'حسناً',
                  style: TextStyle(fontFamily: 'Cairo'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(String time) {
    if (time.isEmpty) return '';
    try {
      final parts = time.split(':');
      var hour = int.parse(parts[0]);
      final minute = parts[1];
      final period = hour >= 12 ? 'م' : 'ص';
      hour = hour % 12;
      if (hour == 0) hour = 12;
      return '$hour:$minute $period';
    } catch (_) {
      return time;
    }
  }
}
