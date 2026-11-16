import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/features/booking/logic/booking_cubit.dart';
import 'package:wrattel/features/booking/logic/booking_state.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/models/booking_response.dart';
import '../../reports/ui/call_report_screen.dart';

class BookingHistoryScreen extends StatefulWidget {
  const BookingHistoryScreen({super.key});

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Force a fresh fetch to ensure Loading state is shown
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookingCubit>().getBookings(isRefresh: true);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'سجل الحجز',
          style: TextStyle(
            color: AppColors.primaryColor,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: AppColors.primaryColor),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(70.h),
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            padding: EdgeInsets.all(4.w),
            height: 50.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: BorderRadius.circular(22.r),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              labelColor: Colors.white,
              unselectedLabelColor: Colors.grey[600],
              labelStyle: TextStyle(
                fontFamily: 'Cairo',
                fontWeight: FontWeight.bold,
                fontSize: 14.sp,
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              overlayColor: WidgetStateProperty.all(Colors.transparent),
              tabs: const [
                Tab(text: 'الجلسات القادمة'),
                Tab(text: 'السجل السابق'),
              ],
            ),
          ),
        ),
      ),
      body: BlocConsumer<BookingCubit, BookingState>(
        listener: (context, state) {
          if (state is JoinCallSuccess) {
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
          }
        },
        builder: (context, state) {
          if (state is BookingLoading || state is BookingInitial) {
            return Skeletonizer(
              enabled: true,
              child: TabBarView(
                controller: _tabController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildSessionsList(
                    bookings: List.generate(
                      5,
                      (index) => BookingModel(
                        bookingId: index,
                        teacher: BookingTeacher(name: 'اسم المعلم يظهر هنا'),
                        slotDetails: SlotDetails(
                          date: '2024-01-01',
                          startTime: '10:00',
                          endTime: '10:30',
                        ),
                      ),
                    ),
                  ),
                  _buildSessionsList(
                    bookings: List.generate(
                      5,
                      (index) => BookingModel(
                        bookingId: index,
                        teacher: BookingTeacher(name: 'اسم المعلم يظهر هنا'),
                        slotDetails: SlotDetails(
                          date: '2024-01-01',
                          startTime: '10:00',
                          endTime: '10:30',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          if (state is BookingSuccess) {
            return TabBarView(
              controller: _tabController,
              physics: const BouncingScrollPhysics(),
              children: [
                _buildSessionsList(bookings: state.upcoming),
                _buildSessionsList(bookings: state.history),
              ],
            );
          }
          if (state is BookingError) {
            return Center(
              child: Text(
                state.errorModel.getErrorMessage(),
                style: TextStyle(fontFamily: 'Cairo', fontSize: 16.sp),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildSessionsList({required List<BookingModel> bookings}) {
    if (bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today_rounded,
                size: 60.sp, color: Colors.grey[300]),
            SizedBox(height: 16.h),
            Text(
              'لا توجد جلسات في هذا القسم',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 16.sp,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 16.h,bottom: 60.h),
      itemCount: bookings.length,
      separatorBuilder: (context, index) => SizedBox(height: 16.h),
      itemBuilder: (context, index) {
        return _buildSessionCard(bookings[index]);
      },
    );
  }

  Widget _buildSessionCard(BookingModel session) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey[100]!),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Avatar
              Container(
                width: 50.w,
                height: 50.w,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                  image: session.teacher?.photo != null
                      ? DecorationImage(
                          image: CachedNetworkImageProvider(session.teacher!.photo!),
                          fit: BoxFit.cover)
                      : null,
                ),
                child: session.teacher?.photo == null
                    ? Icon(Icons.person_rounded,
                        color: AppColors.primaryColor, size: 28.sp)
                    : null,
              ),
              SizedBox(width: 12.w),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.teacher?.name ?? 'معلم',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimaryColor,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(Icons.video_call_rounded,
                            size: 14.sp, color: Colors.grey[500]),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Text(
                            'جلسة مباشرة • 30 دقيقة',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.grey[600],
                              fontFamily: 'Cairo',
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

              // Status Badge
              _buildStatusBadge(session),
            ],
          ),

          Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h),
            child: Divider(color: Colors.grey[100], height: 1),
          ),

          // Date & Time Row
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.calendar_month_rounded,
                        size: 16.sp, color: AppColors.primaryColor),
                    SizedBox(width: 6.w),
                    Text(
                      session.slotDetails?.date ?? '',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimaryColor,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 20.h,
                color: Colors.grey[200],
                margin: EdgeInsets.symmetric(horizontal: 12.w),
              ),
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.access_time_rounded,
                        size: 16.sp, color: Colors.orange),
                    SizedBox(width: 6.w),
                    Text(
                      _formatTo12Hour(session.slotDetails?.startTime),
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimaryColor,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 16.h),
          Row(
            children: [
              if (session.isReported == true)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: 8.w),
                    child: SizedBox(
                      height: 44.h,
                      child: ElevatedButton.icon(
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
                        icon: Icon(
                          Icons.assignment_turned_in_rounded,
                          size: 18.sp,
                          color: Colors.white,
                        ),
                        label: Text(
                          'عرض التقرير',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontFamily: 'Cairo',
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0D9488),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ),
                ),
              if (session.callDetails?.canJoin == true)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: 8.w),
                    child: SizedBox(
                      height: 44.h,
                      child: ElevatedButton(
                        onPressed: () {
                          context.read<BookingCubit>().joinScheduledCall(
                                callSessionId: session.callDetails!.id!,
                                teacherId: session.teacher?.id,
                                teacherName: session.teacher?.name ?? session.teacherName,
                                teacherAvatar: session.teacherImageUrl ?? session.teacherPhoto ?? session.teacher?.photo,
                              );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r)),
                          elevation: 0,
                        ),
                        child: Text(
                          'دخول الجلسة',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontFamily: 'Cairo',
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: SizedBox(
                  height: 44.h,
                  child: OutlinedButton(
                    onPressed: () {
                      _showBookingDetails(
                        context,
                        session,
                        _formatFullTimeRange(
                            session.slotDetails?.startTime, session.slotDetails?.endTime),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFF1F5F9)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r)),
                    ),
                    child: Text(
                      'التفاصيل',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF64748B),
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(BookingModel session) {
    Color color;
    String text;
    Color bgColor;

    if (session.status == 'cancelled') {
      color = Colors.red;
      bgColor = Colors.red.withValues(alpha: 0.1);
      text = 'ملغيه';
    } else if (session.status == 'finished') {
       color = Colors.green;
      bgColor = Colors.green.withValues(alpha: 0.1);
      text = 'انتهت';
    } else if (session.isPast == true) {
      color = Colors.grey;
      bgColor = Colors.grey.withValues(alpha: 0.1);
      text = 'انتهت';
    } else {
      color = Colors.blue;
      bgColor = Colors.blue.withValues(alpha: 0.1);
      text = 'قادمه';
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12.sp,
          fontWeight: FontWeight.bold,
          fontFamily: 'Cairo',
        ),
      ),
    );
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
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => BlocProvider.value(
        value: bookingCubit,
        child: _BookingDetailsSheet(
          session: session,
          fullTimeRange: fullTimeRange,
          canCancel: canCancel,
        ),
      ),
    );
  }
}

// Internal widgets for local use to match premium design
class _BookingDetailsSheet extends StatelessWidget {
  final BookingModel session;
  final String fullTimeRange;
  final bool canCancel;

  const _BookingDetailsSheet({
    required this.session,
    required this.fullTimeRange,
    required this.canCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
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
              padding: EdgeInsets.only(left: 20.w,right: 20.w,top: 24.h,bottom: 60.h),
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
                          color: AppColors.primaryColor.withValues(alpha: 0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 70.w,
                          height: 70.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.white.withValues(alpha: 0.5),
                                width: 3),
                            image: session.teacher?.photo != null
                                ? DecorationImage(
                                    image: CachedNetworkImageProvider(session.teacher!.photo!),
                                    fit: BoxFit.cover)
                                : null,
                          ),
                          child: session.teacher?.photo == null
                              ? Icon(Icons.person_rounded,
                                  color: Colors.white, size: 30.sp)
                              : null,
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
                              Text(
                                'معلم معتمد',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11.sp,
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
                          child: _InfoTile(
                              icon: Icons.calendar_today_rounded,
                              label: 'التاريخ',
                              value: session.slotDetails?.date ?? '',
                              color: const Color(0xFF6366F1))),
                      SizedBox(width: 16.w),
                      Expanded(
                          child: _InfoTile(
                              icon: Icons.access_time_rounded,
                              label: 'وقت الحجز',
                              value: fullTimeRange,
                              color: const Color(0xFFF59E0B))),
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
                        _DetailRow(
                            icon: Icons.timer_outlined,
                            label: 'مدة الجلسة',
                            value: '30 دقيقة'),
                        const Divider(color: Color(0xFFF1F5F9), height: 32),
                        _DetailRow(
                          icon: Icons.info_outline_rounded,
                          label: 'حالة الحجز',
                          value: session.status == 'scheduled'
                              ? 'قادمه'
                              : (session.status == 'finished'
                                  ? 'انتهت'
                                  : 'ملغيه'),
                          valueColor: session.status == 'scheduled'
                              ? AppColors.primaryColor
                              : Colors.grey,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 32.h),
                  Text('تعليمات الحضور',
                      style: AppTextStyles.titleSmall.copyWith(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF1E293B),
                          fontFamily: 'Cairo')),
                  SizedBox(height: 16.h),
                  _InstructionsList(),

                  SizedBox(height: 40.h),
                  if (session.callDetails?.canJoin == true)
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        context.read<BookingCubit>().joinScheduledCall(
                              callSessionId: session.callDetails!.id!,
                              teacherId: session.teacher?.id,
                              teacherName: session.teacher?.name ?? session.teacherName,
                              teacherAvatar: session.teacherImageUrl ?? session.teacherPhoto ?? session.teacher?.photo,
                            );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        minimumSize: Size(double.infinity, 60.h),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.r)),
                      ),
                      child: Text('دخول الجلسة الآن',
                          style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Cairo',
                              color: Colors.white)),
                    )
                  else
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE2E8F0),
                        minimumSize: Size(double.infinity, 60.h),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.r)),
                      ),
                      child: Text('إغلاق',
                          style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Cairo',
                              color: const Color(0xFF475569))),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _InfoTile(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20.sp),
          SizedBox(height: 12.h),
          Text(label,
              style: TextStyle(
                  fontSize: 11.sp,
                  color: Colors.grey[600],
                  fontFamily: 'Cairo')),
          Text(value,
              style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1E293B),
                  fontFamily: 'Cairo'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  const _DetailRow(
      {required this.icon,
      required this.label,
      required this.value,
      this.valueColor});
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey[400], size: 22.sp),
        SizedBox(width: 12.w),
        Text(label,
            style: TextStyle(
                color: Colors.grey[600], fontSize: 13.sp, fontFamily: 'Cairo')),
        const Spacer(),
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14.sp,
                color: valueColor ?? const Color(0xFF1E293B),
                fontFamily: 'Cairo')),
      ],
    );
  }
}

class _InstructionsList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final points = [
      'التواجد قبل الموعد بـ 5 دقائق.',
      'استخدام سماعات الأذن لضمان جودة الصوت.',
      'التأكد من استقرار اتصال الإنترنت.',
    ];
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16.r)),
      child: Column(
        children: points
            .map((p) => Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_rounded,
                          color: AppColors.primaryColor, size: 16.sp),
                      SizedBox(width: 10.w),
                      Expanded(
                          child: Text(p,
                              style: TextStyle(
                                  fontSize: 12.sp,
                                  color: const Color(0xFF475569),
                                  fontFamily: 'Cairo'))),
                    ],
                  ),
                ))
            .toList(),
      ),
    );
  }
}
