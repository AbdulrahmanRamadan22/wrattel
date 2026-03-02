import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/di/dependancy_ingection.dart';
import 'package:wrattel/features/booking/logic/booking_cubit.dart';
import 'package:wrattel/features/booking/logic/booking_state.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/models/booking_response.dart';


// ─── Extensions ───────────────────────────────────────────────────────────────

extension BookingModelX on BookingModel {
  DateTime get dateTime => DateTime.parse(date!);

  TimeOfDay get startTimeOfDay {
    final parts = startTime!.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  bool isOnDate(DateTime selectedDate) {
    if (date == null) return false;
    final d = dateTime;
    return d.year == selectedDate.year &&
        d.month == selectedDate.month &&
        d.day == selectedDate.day;
  }

  String formattedTime(BuildContext context) {
    if (startTime == null) return '';
    final time = startTimeOfDay;
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'ص' : 'م';
    return '$hour:$minute $period';
  }

  bool get isFinished {
     // For simplicity, using "status" or comparing time.
     // If canJoinNow is false and time passed, it's finished.
     // For now, let's use the status from API if available or just date check.
     return status == 'completed' || status == 'cancelled';
  }

  bool get isSoon => canJoinNow ?? false;
}

// ─── Arabic Helpers ───────────────────────────────────────────────────────────

const _kArabicMonths = [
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

const _kArabicWeekdays = ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'];

String arabicMonthYear(DateTime date) =>
    '${_kArabicMonths[date.month - 1]} ${date.year}';

String arabicWeekday(DateTime date) =>
    _kArabicWeekdays[date.weekday - 1]; // weekday: 1=Mon … 7=Sun

// ─── Screen ───────────────────────────────────────────────────────────────────

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  // Current month being viewed
  late DateTime _viewMonth;
  // Currently selected date
  late DateTime _selectedDate;
  // The 7-day window starting day (for the strip)
  late DateTime _stripStart;

  @override
  void initState() {
    super.initState();
    final today = _today();
    _selectedDate = today;
    _viewMonth = DateTime(today.year, today.month);
    _stripStart = _weekStart(today);
  }

  DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  /// Returns Monday of the week containing [date]
  DateTime _weekStart(DateTime date) {
    return date.subtract(Duration(days: date.weekday - 1));
  }

  List<DateTime> get _stripDays =>
      List.generate(7, (i) => _stripStart.add(Duration(days: i)));

  void _previousWeek() => setState(
    () => _stripStart = _stripStart.subtract(const Duration(days: 7)),
  );
  void _nextWeek() =>
      setState(() => _stripStart = _stripStart.add(const Duration(days: 7)));

  void _previousMonth() => setState(() {
    _viewMonth = DateTime(_viewMonth.year, _viewMonth.month - 1);
    _stripStart = _weekStart(DateTime(_viewMonth.year, _viewMonth.month, 1));
    _selectedDate = DateTime(_viewMonth.year, _viewMonth.month, 1);
  });

  void _nextMonth() => setState(() {
    _viewMonth = DateTime(_viewMonth.year, _viewMonth.month + 1);
    _stripStart = _weekStart(DateTime(_viewMonth.year, _viewMonth.month, 1));
    _selectedDate = DateTime(_viewMonth.year, _viewMonth.month, 1);
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<BookingCubit>()..getBookings(isRefresh: true),
      child: BlocBuilder<BookingCubit, BookingState>(
        builder: (context, state) {
          List<BookingModel> currentBookings = [];
          if (state is BookingSuccess) {
            currentBookings = state.bookings;
          }

          final sessionsForSelected = currentBookings
              .where((b) => b.isOnDate(_selectedDate))
              .toList()
            ..sort((a, b) {
              final aParts = a.startTime!.split(':');
              final bParts = b.startTime!.split(':');
              final aMin = int.parse(aParts[0]) * 60 + int.parse(aParts[1]);
              final bMin = int.parse(bParts[0]) * 60 + int.parse(bParts[1]);
              return aMin.compareTo(bMin);
            });

          return RefreshIndicator(
            color: AppColors.primaryColor,
            onRefresh: () => context.read<BookingCubit>().getBookings(isRefresh: true),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _CalendarStrip(
                    viewMonth: _viewMonth,
                    stripDays: _stripDays,
                    selectedDate: _selectedDate,
                    onDaySelected: (d) => setState(() => _selectedDate = d),
                    onPreviousWeek: _previousWeek,
                    onNextWeek: _nextWeek,
                    onPreviousMonth: _previousMonth,
                    onNextMonth: _nextMonth,
                    sessions: currentBookings,
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 40.h),
                  sliver: SliverToBoxAdapter(
                    child: state is BookingLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _SessionsList(
                            selectedDate: _selectedDate,
                            sessions: sessionsForSelected,
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ─── Calendar Strip ───────────────────────────────────────────────────────────

class _CalendarStrip extends StatelessWidget {
  final DateTime viewMonth;
  final List<DateTime> stripDays;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDaySelected;
  final VoidCallback onPreviousWeek;
  final VoidCallback onNextWeek;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final List<BookingModel> sessions;

  const _CalendarStrip({
    required this.viewMonth,
    required this.stripDays,
    required this.selectedDate,
    required this.onDaySelected,
    required this.onPreviousWeek,
    required this.onNextWeek,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.sessions,
  });

  bool _hasSession(DateTime date) => sessions.any((s) => s.isOnDate(date));

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB), // Subtle light grey for premium feel
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppColors.primaryColor.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Month navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _NavIconButton(
                icon: Icons.chevron_left_rounded,
                onTap: onPreviousMonth,
                isPrimary: true,
              ),
              Text(
                arabicMonthYear(viewMonth),
                style: AppTextStyles.titleMedium.copyWith(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimaryColor,
                ),
              ),
              _NavIconButton(
                icon: Icons.chevron_right_rounded,
                onTap: onNextMonth,
                isPrimary: true,
              ),
            ],
          ),
          SizedBox(height: 24.h),
          // Week navigation + Days
          Row(
            children: [
              _NavIconButton(
                icon: Icons.arrow_back_ios_new_rounded,
                onTap: onPreviousWeek,
                size: 13,
                isPrimary: false,
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: stripDays
                      .map(
                        (date) => Flexible(
                          child: _DayItem(
                            date: date,
                            isSelected:
                                date.day == selectedDate.day &&
                                date.month == selectedDate.month,
                            isToday:
                                date.day == DateTime.now().day &&
                                date.month == DateTime.now().month,
                            hasSession: _hasSession(date),
                            onTap: () => onDaySelected(date),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              _NavIconButton(
                icon: Icons.arrow_forward_ios_rounded,
                onTap: onNextWeek,
                size: 13,
                isPrimary: false,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NavIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final bool isPrimary;

  const _NavIconButton({
    required this.icon,
    required this.onTap,
    this.size = 20,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.all(isPrimary ? 12.w : 10.w),
          decoration: BoxDecoration(
            color: isPrimary
                ? AppColors.primaryColor.withValues(alpha: 0.08)
                : Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: AppColors.primaryColor.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            size: size.sp,
            color: AppColors.primaryColor.withValues(alpha: 0.8),
          ),
        ),
      ),
    );
  }
}

class _DayItem extends StatelessWidget {
  final DateTime date;
  final bool isSelected;
  final bool isToday;
  final bool hasSession;
  final VoidCallback onTap;

  const _DayItem({
    required this.date,
    required this.isSelected,
    required this.isToday,
    required this.hasSession,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.linear,
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 6.w),
        margin: EdgeInsets.symmetric(horizontal: 1.w),
        decoration: BoxDecoration(
          gradient: isSelected 
              ? AppColors.primaryGradient 
              : null,
          color: !isSelected && isToday 
              ? AppColors.lightMint.withValues(alpha: 0.3) 
              : isSelected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primaryColor.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
          border: !isSelected && isToday 
              ? Border.all(
                  color: AppColors.primaryColor.withValues(alpha: 0.2),
                  width: 1,
                )
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              arabicWeekday(date),
              style: AppTextStyles.caption.copyWith(
                fontSize: 12.sp,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.textSecondaryColor,
              ),
            ),
            SizedBox(height: 10.h),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${date.day}',
                maxLines: 1,
                softWrap: false,
                style: AppTextStyles.labelMedium.copyWith(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : AppColors.textPrimaryColor,
                ),
              ),
            ),
            if (hasSession && !isSelected) ...[
              SizedBox(height: 4.h),
              Container(
                width: 4.w,
                height: 4.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryColor.withValues(alpha: 0.6),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ─── Sessions List ────────────────────────────────────────────────────────────

class _SessionsList extends StatelessWidget {
  final DateTime selectedDate;
  final List<BookingModel> sessions;

  const _SessionsList({required this.selectedDate, required this.sessions});

  String _formattedSelectedDate() {
    final day = selectedDate.day;
    final month = _kArabicMonths[selectedDate.month - 1];
    return '$day $month';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: AppColors.lightMint,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.calendar_today_rounded,
                color: AppColors.primaryColor,
                size: 20.sp,
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              'دروس اليوم',
              style: AppTextStyles.titleSmall.copyWith(
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimaryColor,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.more_horiz_rounded,
              color: const Color(0xFF9CA3AF),
              size: 28.sp,
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: EdgeInsets.only(left: 50.w),
            child: Text(
              '${_formattedSelectedDate()}، ${arabicWeekday(selectedDate)}',
              style: AppTextStyles.caption.copyWith(
                fontSize: 13.sp,
                color: const Color(0xFF9CA3AF),
              ),
            ),
          ),
        ),
        SizedBox(height: 24.h),
        if (sessions.isEmpty)
          _EmptySessionsPlaceholder()
        else
          Stack(
            children: [
              // Vertical Timeline Line
              Positioned(
                right: 0,
                left: 5.w,
                top: 20.h,
                bottom: 20.h,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: 1.5.w,
                    color: const Color(0xFFE5E7EB),
                  ),
                ),
              ),
              // Session Items
              Column(
                children: sessions
                    .map((s) => _SessionCard(session: s, date: selectedDate))
                    .toList(),
              ),
            ],
          ),
      ],
    );
  }
}

class _EmptySessionsPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 80.h),
      child: Column(
        children: [
          Icon(
            Icons.event_busy_rounded,
            size: 64.sp,
            color: const Color(0xFFE5E7EB),
          ),
          SizedBox(height: 24.h),
          Text(
            'لا توجد جلسات مجدولة لهذا اليوم',
            style: AppTextStyles.titleSmall.copyWith(
              color: const Color(0xFF9CA3AF),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Session Card ─────────────────────────────────────────────────────────────

class _SessionCard extends StatelessWidget {
  final BookingModel session;
  final DateTime date;

  const _SessionCard({required this.session, required this.date});

  @override
  Widget build(BuildContext context) {
    final isFinished = session.isFinished;
    final isActive = session.isSoon;

    return Padding(
      padding: EdgeInsets.only(bottom: 24.h),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Left content (Timeline Label)
            SizedBox(
              width: 60.w,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Dot on timeline
                  Positioned(
                    left: -2.w,
                    child: Container(
                      width: 10.w,
                      height: 10.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(
                          color: isActive
                              ? AppColors.primaryColor
                              : const Color(0xFFD1D5DB),
                          width: 2.5,
                        ),
                      ),
                    ),
                  ),
                  // Time label
                  Text(
                    session.formattedTime(context),
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: isActive
                          ? AppColors.primaryColor
                          : const Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 16.w),
            // Right content (Card)
            Expanded(
              child: Container(
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(
                    color: isActive
                        ? AppColors.primaryColor.withValues(alpha: 0.15)
                        : const Color(0xFFE5E7EB),
                    width: isActive ? 1.5 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          session.teacher?.name ?? 'معلم',
                          style: AppTextStyles.titleSmall.copyWith(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            color: isFinished
                                ? AppColors.textSecondaryColor
                                : AppColors.textPrimaryColor,
                          ),
                        ),
                        const Spacer(),
                        if (!isFinished && !isActive)
                          _StatusBadgeSmall(
                            label: 'قريباً',
                            color: AppColors.primaryColor.withValues(alpha: 0.1),
                            textColor: AppColors.primaryColor,
                          )
                        else if (isActive)
                          _StatusBadgeSmall(
                            label: 'متاح الآن',
                            color: AppColors.primaryColor,
                            textColor: Colors.white,
                          )
                        else
                          _StatusBadgeSmall(
                            label: 'انتهى',
                            color: const Color(0xFFF3F4F6),
                            textColor: const Color(0xFF9CA3AF),
                          ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    Row(
                      children: [
                        _MetaItem(
                          icon: Icons.access_time,
                          label: '${session.deductedMinutes ?? 0} دقيقة',
                        ),
                        SizedBox(width: 12.w),
                        _MetaItem(
                          icon: Icons.person_outline_rounded,
                          label: session.teacher?.name ?? '',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadgeSmall extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;

  const _StatusBadgeSmall({
    required this.label,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: color == AppColors.primaryColor 
            ? [
                BoxShadow(
                  color: AppColors.primaryColor.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                )
              ] 
            : null,
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14.sp, color: AppColors.primaryColor.withValues(alpha: 0.4)),
        SizedBox(width: 4.w),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            fontSize: 12.sp,
            color: const Color(0xFF9CA3AF),
          ),
        ),
      ],
    );
  }
}
