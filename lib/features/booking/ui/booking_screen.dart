import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/booking/logic/booking_cubit.dart';
import 'package:wrattel/features/booking/logic/booking_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/models/booking_response.dart';
import '../../../../core/routing/routes_name.dart';
import 'package:intl/intl.dart';
import '../../reports/ui/call_report_screen.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  DateTime? _selectedDate;
  late ScrollController _dateScrollController;
  DateTime _focusedMonth = DateTime.now();

  List<BookingModel> _bookings = [];

  bool _isFirstLoad = true;

  @override
  void initState() {
    super.initState();
    _dateScrollController = ScrollController();
    _dateScrollController.addListener(_onScroll);

    final cubit = context.read<BookingCubit>();
    final state = cubit.state;
    if (state is BookingSuccess) {
      _bookings = state.upcoming;
      _isFirstLoad = false;
    } else if (!cubit.isLoaded && state is! BookingLoading) {
      cubit.getUpcomingBookings();
    }
  }

  void _onScroll() {
    final offset = _dateScrollController.offset;
    final itemWidth = 72.w; // Estimated width per item (60w + 12w margin)
    final index = (offset / itemWidth).floor();
    final adjustedIndex = index > 0 ? index - 1 : 0;

    final midnightNow = DateTime.now().copyWith(
      hour: 0,
      minute: 0,
      second: 0,
      millisecond: 0,
      microsecond: 0,
    );
    final date = midnightNow.add(Duration(days: adjustedIndex));
    if (date.month != _focusedMonth.month) {
      setState(() {
        _focusedMonth = date;
      });
    }
  }

  @override
  void dispose() {
    _dateScrollController.dispose();
    super.dispose();
  }

  String _formatTo12Hour(String? time24) {
    if (time24 == null || time24.isEmpty) return '';
    try {
      final parts = time24.split(':');
      int hour = int.parse(parts[0]);
      final minute = parts[1];

      final isPM = hour >= 12;
      final period = isPM ? 'م' : 'ص';

      hour = hour % 12;
      if (hour == 0) hour = 12;

      return '$hour:$minute $period';
    } catch (e) {
      return time24;
    }
  }

  String _formatFullTimeRange(String? start24, String? end24) {
    if (start24 == null || end24 == null) return '';
    try {
      final startParts = start24.split(':');
      final endParts = end24.split(':');

      int startHour = int.parse(startParts[0]);
      final startMin = startParts[1];
      int endHour = int.parse(endParts[0]);
      final endMin = endParts[1];

      final startIsPM = startHour >= 12;
      final endIsPM = endHour >= 12;

      final startPeriod = startIsPM ? 'م' : 'ص';
      final endPeriod = endIsPM ? 'م' : 'ص';

      startHour = startHour % 12;
      if (startHour == 0) startHour = 12;
      endHour = endHour % 12;
      if (endHour == 0) endHour = 12;

      if (startPeriod == endPeriod) {
        return 'من $startHour:$startMin إلى $endHour:$endMin $endPeriod';
      } else {
        return 'من $startHour:$startMin $startPeriod إلى $endHour:$endMin $endPeriod';
      }
    } catch (e) {
      return '$start24 - $end24';
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime initialDate = _selectedDate ?? now;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2027),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primaryColor,
              onPrimary: Colors.white,
              onSurface: const Color(0xFF1E293B),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _focusedMonth = picked;
      });

      final midnightNow = DateTime.now().copyWith(
        hour: 0,
        minute: 0,
        second: 0,
        millisecond: 0,
        microsecond: 0,
      );
      final difference = picked.difference(midnightNow).inDays;
      if (difference >= -1 && difference <= 90) {
        final itemWidth = 72.w;
        final scrollPosition = (difference + 1) * itemWidth;
        _dateScrollController.animateTo(
          scrollPosition.clamp(
            0.0,
            _dateScrollController.position.maxScrollExtent,
          ),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),

      body: Column(
        children: [
          _buildPremiumDateHeader(),
          _buildPremiumDateFilter(),
          Expanded(
            child: BlocListener<BookingCubit, BookingState>(
              listener: (context, state) {
                if (state is BookingSuccess) {
                  setState(() {
                    _bookings = state.upcoming;
                    _isFirstLoad = false;
                  });
                } else if (state is JoinCallSuccess) {
                  // Navigate to VoiceSessionScreen using the mapped data
                  Navigator.pushNamed(
                    context,
                    RoutesName.voiceSessionScreen,
                    arguments: {
                      'joinResponse': state.response.toJoinSessionResponse(),
                      'sessionId': state.bookingId ?? 0,
                      'teacherId': state.teacherId,
                      'teacherName': state.teacherName,
                      'teacherAvatar': state.teacherAvatar,
                      'targetType': 'slot',
                      'isPrivateCall': false,
                    },
                  );
                } else if (state is CancelBookingLoading) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'جاري إلغاء الحجز...',
                        style: TextStyle(fontFamily: 'Cairo'),
                      ),
                      backgroundColor: Colors.blue,
                      duration: Duration(seconds: 1),
                    ),
                  );
                } else if (state is CancelBookingSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        state.response.message ?? 'تم إلغاء الحجز بنجاح',
                        style: const TextStyle(fontFamily: 'Cairo'),
                      ),
                      backgroundColor: AppColors.successColor,
                    ),
                  );
                  // The Dialog is closed by its own listener.
                  // We pop the Bottom Sheet here.
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                  // Refresh the bookings list to reflect the cancellation
                  context.read<BookingCubit>().getUpcomingBookings(isRefresh: true);
                } else if (state is BookingError) {
                  _isFirstLoad = false;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        state.errorModel.getErrorMessage(),
                        style: const TextStyle(color: Colors.white),
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: BlocBuilder<BookingCubit, BookingState>(
                builder: (context, state) {
                  if (_isFirstLoad && (state is BookingLoading || state is BookingInitial)) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  var bookings = _bookings;
                  if (_selectedDate != null) {
                    final dateStr = DateFormat(
                      'yyyy-MM-dd',
                    ).format(_selectedDate!);
                    bookings = bookings
                        .where((b) => b.slotDetails?.date == dateStr)
                        .toList();
                  }

                  return RefreshIndicator(
                    onRefresh: () => context.read<BookingCubit>().getUpcomingBookings(
                      isRefresh: true,
                    ),
                    color: AppColors.primaryColor,
                    child: (bookings.isEmpty && state is! BookingLoading)
                        ? SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: SizedBox(
                              height: 0.6.sh,
                              child: _buildEmptyState(),
                            ),
                          )
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.all(16.w),
                            itemCount: bookings
                                .where(
                                  (b) =>
                                      // New API: status is null, treat as upcoming if not explicitly past
                                      (b.status == null ||
                                          b.status == 'scheduled' ||
                                          b.status == 'ongoing') &&
                                      b.isPast != true,
                                )
                                .length,
                            itemBuilder: (context, index) {
                              final filtered = bookings
                                  .where(
                                    (b) =>
                                        (b.status == null ||
                                            b.status == 'scheduled' ||
                                            b.status == 'ongoing') &&
                                        b.isPast != true,
                                  )
                                  .toList();
                              final session = filtered[index];
                              return _SessionCard(
                                session: session,
                                formattedTime: _formatTo12Hour(
                                  session.slotDetails?.startTime,
                                ),
                                fullTimeRange: _formatFullTimeRange(
                                  session.slotDetails?.startTime,
                                  session.slotDetails?.endTime,
                                ),
                              );
                            },
                          ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumDateHeader() {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 12.h),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('MMMM yyyy', 'ar').format(_focusedMonth),
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w900,
                  fontSize: 22.sp,
                  color: const Color(0xFF0F172A),
                  fontFamily: 'Cairo',
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    'جلساتك المجدولة',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 13.sp,
                    ),
                  ),
                ],
              ),
            ],
          ),
          IconButton(
            onPressed: () => _selectDate(context),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.primaryColor.withValues(alpha: 0.1),
              padding: EdgeInsets.all(12.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
            ),
            icon: Icon(
              Icons.calendar_month_rounded,
              color: AppColors.primaryColor,
              size: 24.sp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumDateFilter() {
    final now = DateTime.now();
    final midnightNow = now.copyWith(
      hour: 0,
      minute: 0,
      second: 0,
      millisecond: 0,
      microsecond: 0,
    );
    return Container(
      height: 110.h,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: ListView.builder(
        controller: _dateScrollController,
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: 91,
        itemBuilder: (context, index) {
          if (index == 0) {
            final isSelected = _selectedDate == null;
            return GestureDetector(
              onTap: () => setState(() => _selectedDate = null),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: EdgeInsets.only(right: 12.w, top: 12.h, bottom: 12.h),
                width: 70.w,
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
                      : null,
                  color: isSelected ? null : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: isSelected
                        ? Colors.transparent
                        : const Color(0xFFF1F5F9),
                    width: 1.5,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primaryColor.withValues(
                              alpha: 0.4,
                            ),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.apps_rounded,
                      size: 20.sp,
                      color: isSelected ? Colors.white : AppColors.primaryColor,
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'الكل',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w900,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF1E293B),
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final date = midnightNow.add(Duration(days: index - 1));
          final isSelected =
              _selectedDate != null &&
              _selectedDate!.year == date.year &&
              _selectedDate!.month == date.month &&
              _selectedDate!.day == date.day;
          final isToday =
              date.day == now.day &&
              date.month == now.month &&
              date.year == now.year;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedDate = date;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: EdgeInsets.only(right: 12.w, top: 12.h, bottom: 12.h),
              width: 60.w,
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
                    : null,
                color: isSelected
                    ? null
                    : (isToday
                          ? AppColors.primaryColor.withValues(alpha: 0.05)
                          : Colors.transparent),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: isSelected
                      ? Colors.transparent
                      : (isToday
                            ? AppColors.primaryColor.withValues(alpha: 0.3)
                            : const Color(0xFFF1F5F9)),
                  width: 1.5,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primaryColor.withValues(alpha: 0.4),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('E', 'ar').format(date),
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? Colors.white70
                          : (isToday
                                ? AppColors.primaryColor
                                : AppColors.textSecondaryColor),
                      fontFamily: 'Cairo',
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    date.day.toString(),
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w900,
                      color: isSelected
                          ? Colors.white
                          : (isToday
                                ? AppColors.primaryColor
                                : const Color(0xFF1E293B)),
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(30.w),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.calendar_today_outlined,
              size: 64.sp,
              color: const Color(0xFF94A3B8),
            ),
          ),
          SizedBox(height: 24.h),
          Text(
            'لا توجد حجوزات في هذا اليوم',
            style: AppTextStyles.titleMedium.copyWith(
              color: const Color(0xFF475569),
              fontWeight: FontWeight.w900,
              fontFamily: 'Cairo',
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'جرّب اختيار يوم آخر أو عرض كافة الحجوزات',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondaryColor,
            ),
          ),
          if (_selectedDate != null)
            Padding(
              padding: EdgeInsets.only(top: 24.h),
              child: ElevatedButton(
                onPressed: () => setState(() => _selectedDate = null),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: 32.w,
                    vertical: 12.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15.r),
                  ),
                ),
                child: const Text(
                  'عرض كافة الحجوزات',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final BookingModel session;
  final String formattedTime;
  final String fullTimeRange;
  const _SessionCard({
    required this.session,
    required this.formattedTime,
    required this.fullTimeRange,
  });

  @override
  Widget build(BuildContext context) {
    // Initial isActive comes from API, but we enhance it with local time logic
    bool isActive = session.callDetails?.canJoin == true ||
        session.status == 'ongoing';

    final now = DateTime.now();
    if (!isActive &&
        session.slotDetails?.startTime != null &&
        session.slotDetails?.date != null &&
        session.status != 'finished' &&
        session.status != 'missed') {
      try {
        final startTime = DateTime.parse(
          "${session.slotDetails!.date} ${session.slotDetails!.startTime}",
        );
        final endTime = DateTime.parse(
          "${session.slotDetails!.date} ${session.slotDetails!.endTime}",
        );
        // Allow joining 5 minutes before start
        final joinStartTime = startTime.subtract(const Duration(minutes: 5));

        if (now.isAfter(joinStartTime) && now.isBefore(endTime)) {
          isActive = true;
        }
      } catch (e) {
        debugPrint('Error calculating local isActive: $e');
      }
    }

    return Padding(
      padding: EdgeInsets.only(bottom: 24.h),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Timeline Side (LEFT) - As requested
            SizedBox(
              width: 55.w,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formattedTime,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.titleSmall.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primaryColor,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ),
                  if (session.slotDetails?.date != null) ...[
                    SizedBox(height: 2.h),
                    Text(
                      session.slotDetails!.date!,
                      style: TextStyle(
                        fontSize: 9.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondaryColor.withValues(
                          alpha: 0.6,
                        ),
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                  SizedBox(height: 8.h),
                  Expanded(
                    child: Container(
                      width: 1.5,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primaryColor.withValues(alpha: 0.4),
                            const Color(0xFFF1F5F9),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Status and Content Side (RIGHT)
            Expanded(
              child: GestureDetector(
                onTap: () =>
                    _showBookingDetails(context, session, fullTimeRange),
                child: Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ],
                    border: Border.all(
                      color: isActive
                          ? AppColors.primaryColor
                          : AppColors.borderColor.withValues(alpha: 0.8),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Teacher Image (Now Left)
                          GestureDetector(
                            onTap: () {
                              if (session.teacher?.id != null) {
                                Navigator.pushNamed(
                                  context,
                                  RoutesName.teacherProfileScreen,
                                  arguments: {
                                    'teacherId': session.teacher!.id,
                                    'initialTabIndex': 0,
                                  },
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'بيانات المعلم غير متوفرة حالياً',
                                    ),
                                  ),
                                );
                              }
                            },
                            child: Hero(
                              tag: 'teacher_image_${session.bookingId}',
                              child: Container(
                                width: 50.w,
                                height: 50.w,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFFF1F5F9),
                                    width: 1.5,
                                  ),
                                  image: DecorationImage(
                                    image: (session.teacher?.photo != null)
                                        ? CachedNetworkImageProvider(session.teacher!.photo!)
                                        : const AssetImage(
                                                'assets/images/default_avatar.png',
                                              )
                                              as ImageProvider,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          SizedBox(width: 8.w),

                          // Teacher Info (Center, Align Right)
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                if (session.teacher?.id != null) {
                                  Navigator.pushNamed(
                                    context,
                                    RoutesName.teacherProfileScreen,
                                    arguments: {
                                      'teacherId': session.teacher!.id,
                                      'initialTabIndex': 0,
                                    },
                                  );
                                } else {
                                  // If teacher ID is null, we can still show booking details instead of doing nothing
                                  _showBookingDetails(
                                    context,
                                    session,
                                    fullTimeRange,
                                  );
                                }
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,

                                // mainAxisAlignment:
                                children: [
                                  Text(
                                    session.teacher?.name ?? 'معلم',
                                    style: AppTextStyles.titleSmall.copyWith(
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimaryColor,
                                      fontFamily: 'Cairo',
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  SizedBox(height: 3.h),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.video_call_rounded,
                                        size: 14.sp,
                                        color: AppColors.primaryColor,
                                      ),
                                      SizedBox(width: 4.w),
                                      Expanded(
                                        child: Text(
                                          ' 30 دقيقة • جلسة مباشرة',
                                          style: AppTextStyles.caption.copyWith(
                                            fontSize: 10.sp,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textSecondaryColor,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),

                          SizedBox(width: 10.w),

                          // Status Badge (Now Right)
                          _StatusBadgeSmall(
                            label: isActive ? 'متاح الآن' : 'قادمه',
                            color: isActive
                                ? AppColors.primaryColor
                                : AppColors.primaryColor.withValues(
                                    alpha: 0.08,
                                  ),
                            textColor: isActive
                                ? Colors.white
                                : AppColors.primaryColor,
                          ),
                        ],
                      ),

                      SizedBox(height: 6.h),

                      // Bottom Row: Details Button (Far Left)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (session.isReported == true) ...[
                            ElevatedButton(
                              onPressed: () {
                                final bookingId = session.bookingId ??
                                    (session.callId is int
                                        ? session.callId as int
                                        : (session.callId != null
                                            ? int.tryParse(session.callId.toString())
                                            : session.callDetails?.id));
                                if (bookingId != null) {
                                  Navigator.pushNamed(
                                    context,
                                    RoutesName.callReportScreen,
                                    arguments: {
                                      'id': bookingId,
                                      'type': ReportType.booking,
                                      'teacherName': session.teacher?.name,
                                      'teacherPhoto': session.teacher?.photo,
                                      'sessionDate': session.slotDetails?.date,
                                    },
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0D9488),
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 8.h,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                elevation: 0,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.assignment_turned_in_rounded, size: 15.sp),
                                  SizedBox(width: 5.w),
                                  Text(
                                    'عرض التقرير',
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Cairo',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 8.w),
                          ],
                          if (isActive) ...[
                            ElevatedButton(
                              onPressed: () {
                                if (session.bookingId != null) {
                                  context.read<BookingCubit>().joinScheduledCall(
                                        callSessionId: session.bookingId!,
                                        teacherId: session.teacher?.id,
                                        teacherName: session.teacher?.name ?? session.teacherName,
                                        teacherAvatar: session.teacherImageUrl ?? session.teacherPhoto ?? session.teacher?.photo,
                                      );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryColor,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16.w,
                                  vertical: 8.h,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                elevation: 0,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.videocam_rounded, size: 16.sp),
                                  SizedBox(width: 6.w),
                                  Text(
                                    'دخول الجلسة',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Cairo',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 12.w),
                          ],
                          GestureDetector(
                            onTap: () => _showBookingDetails(
                              context,
                              session,
                              fullTimeRange,
                            ),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 14.w,
                                vertical: 8.h,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.info_outline_rounded,
                                    size: 14.sp,
                                    color: const Color(0xFF64748B),
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    'التفاصيل',
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFF64748B),
                                      fontFamily: 'Cairo',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _showBookingDetails(
  BuildContext context,
  BookingModel session,
  String fullTimeRange,
) {
  bool canCancel = false;
  if (session.slotDetails?.date != null &&
      session.slotDetails?.startTime != null &&
      session.status == 'scheduled') {
    try {
      final parts = session.slotDetails!.startTime!.split(':');
      final dateParts = session.slotDetails!.date!.split('-');
      if (parts.length >= 2 && dateParts.length == 3) {
        final sessionDateTime = DateTime(
          int.parse(dateParts[0]),
          int.parse(dateParts[1]),
          int.parse(dateParts[2]),
          int.parse(parts[0]),
          int.parse(parts[1]),
        );
        final now = DateTime.now();
        final difference = sessionDateTime.difference(now);
        if (difference.inMinutes >= 90) {
          canCancel = true;
        }
      }
    } catch (e) {
      debugPrint('Error parsing date for cancel check: $e');
    }
  }

  final bookingCubit = context.read<BookingCubit>();

  // Initial isActive comes from API, but we enhance it with local time logic
  bool isActive = session.callDetails?.canJoin == true ||
      session.status == 'ongoing';

  final now = DateTime.now();
  if (!isActive &&
      session.slotDetails?.startTime != null &&
      session.slotDetails?.date != null &&
      session.status != 'finished' &&
      session.status != 'missed') {
    try {
      final startTime = DateTime.parse(
        "${session.slotDetails!.date} ${session.slotDetails!.startTime}",
      );
      final endTime = DateTime.parse(
        "${session.slotDetails!.date} ${session.slotDetails!.endTime}",
      );
      // Allow joining 5 minutes before start
      final joinStartTime = startTime.subtract(const Duration(minutes: 5));

      if (now.isAfter(joinStartTime) && now.isBefore(endTime)) {
        isActive = true;
      }
    } catch (e) {
      debugPrint('Error calculating local isActive: $e');
    }
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => BlocProvider.value(
      value: bookingCubit,
      child: Container(
        height: MediaQuery.of(sheetContext).size.height * 0.85,
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
        ),
        child: Column(
          children: [
            SizedBox(height: 12.h),
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primaryColor,
                            AppColors.primaryColor.withValues(alpha: 0.8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(28.r),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryColor.withValues(
                              alpha: 0.3,
                            ),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Hero(
                            tag: 'teacher_${session.bookingId}',
                            child: Container(
                              width: 70.w,
                              height: 70.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.5),
                                  width: 3,
                                ),
                                image: DecorationImage(
                                  image: (session.teacher?.photo != null)
                                      ? CachedNetworkImageProvider(session.teacher!.photo!)
                                      : const AssetImage(
                                              'assets/images/default_avatar.png',
                                            )
                                            as ImageProvider,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  session.teacher?.name ?? 'معلم',
                                  style: AppTextStyles.titleMedium.copyWith(
                                    fontSize: 22.sp,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 4.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(20.r),
                                  ),
                                  child: Text(
                                    'معلم معتمد',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11.sp,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 24.h),

                    Row(
                      children: [
                        Expanded(
                          child: _DetailSmallCard(
                            icon: Icons.calendar_today_rounded,
                            label: 'التاريخ',
                            value: session.slotDetails?.date ?? '',
                            color: const Color(0xFF6366F1),
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: _DetailSmallCard(
                            icon: Icons.access_time_rounded,
                            label: 'الوقت (من - إلى)',
                            value: fullTimeRange,
                            color: const Color(0xFFF59E0B),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 16.h),

                    Container(
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24.r),
                        border: Border.all(color: const Color(0xFFF1F5F9)),
                      ),
                      child: Column(
                        children: [
                          _DetailRowPremium(
                            icon: Icons.timer_outlined,
                            label: 'مدة الجلسة',
                            value: '30 دقيقة',
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            child: const Divider(
                              height: 1,
                              color: Color(0xFFF1F5F9),
                            ),
                          ),
                          _DetailRowPremium(
                            icon: Icons.info_outline_rounded,
                            label: 'حالة الحجز',
                            value: session.status == 'scheduled'
                                ? 'قادمه'
                                : (session.status == 'finished'
                                      ? 'انتهت'
                                      : 'ملغيه'),
                            valueColor: session.status == 'scheduled'
                                ? AppColors.primaryColor
                                : const Color(0xFF94A3B8),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 24.h),

                    if (session.callDetails?.channelName != null)
                      Container(
                        padding: EdgeInsets.all(20.w),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF0F172A),
                              const Color(0xFF1E293B),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24.r),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.videocam_rounded,
                                color: Colors.white,
                                size: 24.sp,
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'معرف الجلسة',
                                    style: AppTextStyles.labelSmall.copyWith(
                                      color: const Color(0xFF94A3B8),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    session.callDetails!.channelName!,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                    SizedBox(height: 32.h),

                    Text(
                      'تعليمات الحضور',
                      style: AppTextStyles.titleSmall.copyWith(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w900,
                        color: const Color(0xFF1E293B),
                        fontFamily: 'Cairo',
                      ),
                    ),
                    SizedBox(height: 16.h),
                    _InstructionCard(
                      points: [
                        'التواجد قبل الموعد بـ 5 دقائق.',
                        'استخدام سماعات الأذن لضمان جودة الصوت.',
                        'التأكد من استقرار اتصال الإنترنت.',
                      ],
                    ),

                    SizedBox(height: 40.h),

                    if (isActive)
                      _JoinButtonLarge(
                        onPressed: () {
                          if (session.bookingId != null) {
                            Navigator.pop(sheetContext); // Close details
                            bookingCubit.joinScheduledCall(
                              callSessionId: session.bookingId!,
                              teacherId: session.teacher?.id,
                              teacherName: session.teacher?.name ?? session.teacherName,
                              teacherAvatar: session.teacherImageUrl ?? session.teacherPhoto ?? session.teacher?.photo,
                            );
                          }
                        },
                      )
                    else if (session.status != 'finished')
                      _JoinButtonLargeDisabled(onPressed: () {})
                    else
                      ElevatedButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE2E8F0),
                          foregroundColor: const Color(0xFF475569),
                          minimumSize: Size(double.infinity, 60.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'إغلاق',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),

                    if (session.status == 'scheduled' &&
                        session.callDetails?.canJoin != true) ...[
                      SizedBox(height: 12.h),
                      ElevatedButton(
                        onPressed: canCancel
                            ? () => _showCancelConfirmation(
                                sheetContext,
                                bookingCubit,
                                session,
                              )
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: AppColors.errorColor,
                          minimumSize: Size(double.infinity, 60.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.r),
                            side: BorderSide(
                              color: canCancel
                                  ? AppColors.errorColor
                                  : Colors.grey.withValues(alpha: 0.3),
                            ),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          canCancel
                              ? 'إلغاء الحجز'
                              : 'لا يمكن الإلغاء (متبقي أقل من ساعة ونصف)',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Cairo',
                            color: canCancel
                                ? AppColors.errorColor
                                : Colors.grey,
                          ),
                        ),
                      ),
                    ],

                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

void _showCancelConfirmation(
  BuildContext context,
  BookingCubit bookingCubit,
  BookingModel session,
) {
  showDialog(
    context: context,
    builder: (_) => BlocProvider.value(
      value: bookingCubit,
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: AppColors.errorColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.errorColor,
                  size: 32.sp,
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                'تأكيد إلغاء الحجز',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w900,
                  fontSize: 18.sp,
                  color: AppColors.textPrimaryColor,
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                'هل أنت متأكد من رغبتك في إلغاء الحجز مع ${session.teacher?.name ?? 'المعلم'}؟\nسيتم إعادة الدقائق لرصيدك.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14.sp,
                  color: AppColors.textSecondaryColor,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 32.h),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                      ),
                      child: Text(
                        'تراجع',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontWeight: FontWeight.bold,
                          color: AppColors.textSecondaryColor,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    flex: 2,
                    child: BlocConsumer<BookingCubit, BookingState>(
                      listener: (context, state) {
                        if (state is CancelBookingSuccess) {
                          Navigator.pop(context); // Close dialog
                        }
                      },
                      builder: (context, state) {
                        final isLoading = state is CancelBookingLoading;
                        return ElevatedButton(
                          onPressed: isLoading
                              ? null
                              : () {
                                  final idToCancel = session.slotDetails?.id ?? session.bookingId;
                                  if (idToCancel != null) {
                                    bookingCubit.cancelBooking(idToCancel);
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('عذراً لا يوجد معرف لهذا الحجز لإلغائه'),
                                      ),
                                    );
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.errorColor,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 14.h),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                          ),
                          child: isLoading
                              ? SizedBox(
                                  height: 18.h,
                                  width: 18.h,
                                  child: const CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  'تأكيد الإلغاء',
                                  style: TextStyle(
                                    fontFamily: 'Cairo',
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14.sp,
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
      ),
    ),
  );
}

class _DetailSmallCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _DetailSmallCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(icon, color: color, size: 20.sp),
          ),
          SizedBox(height: 12.h),
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: const Color(0xFF64748B),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: AppTextStyles.bodyLarge.copyWith(
              fontWeight: FontWeight.w900,
              fontSize: 11.sp,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRowPremium extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRowPremium({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF94A3B8), size: 22.sp),
        SizedBox(width: 12.w),
        Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(
            color: const Color(0xFF64748B),
            fontWeight: FontWeight.w600,
            fontFamily: 'Cairo',
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: AppTextStyles.bodyLarge.copyWith(
            fontWeight: FontWeight.w800,
            color: valueColor ?? const Color(0xFF1E293B),
            fontFamily: 'Cairo',
          ),
        ),
      ],
    );
  }
}

class _InstructionCard extends StatelessWidget {
  final List<String> points;
  const _InstructionCard({required this.points});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Column(
        children: points
            .map(
              (p) => Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: EdgeInsets.only(top: 8.h),
                      width: 6.w,
                      height: 6.w,
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        p,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: const Color(0xFF475569),
                          fontWeight: FontWeight.w600,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _JoinButtonLarge extends StatelessWidget {
  final VoidCallback onPressed;
  const _JoinButtonLarge({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
          minimumSize: Size(double.infinity, 64.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.videocam_rounded, size: 24.sp),
            SizedBox(width: 12.w),
            Text(
              'دخول الجلسة الآن',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w900,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _JoinButtonLargeDisabled extends StatelessWidget {
  final VoidCallback onPressed;
  const _JoinButtonLargeDisabled({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 64.h,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.videocam_off_rounded,
              size: 24.sp,
              color: const Color(0xFF94A3B8),
            ),
            SizedBox(width: 12.w),
            Text(
              'الجلسة لم تبدأ بعد',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF94A3B8),
                fontFamily: 'Cairo',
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
                ),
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
