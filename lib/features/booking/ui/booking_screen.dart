import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/booking/logic/booking_cubit.dart';
import 'package:wrattel/features/booking/logic/booking_state.dart';
import 'package:wrattel/features/teacher/data/models/teachers_response.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/models/booking_response.dart';
import 'package:wrattel/features/teacher/logic/teacher_cubit.dart';
import '../../../../core/routing/routes_name.dart';
import 'package:intl/intl.dart';
import '../../home/data/models/join_session_response.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime? _selectedDate;
  late ScrollController _dateScrollController;
  DateTime _focusedMonth = DateTime.now();

  @override
  void initState() {
    super.initState();
    _dateScrollController = ScrollController();
    _dateScrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final offset = _dateScrollController.offset;
    final index = (offset / 72.w).floor();
    final adjustedIndex = index > 0 ? index - 1 : 0;
    final date = DateTime.now().add(Duration(days: adjustedIndex));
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
      final period = isPM ? 'مساءً' : 'صباحاً';
      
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
      
      final startPeriod = startIsPM ? 'مساءً' : 'صباحاً';
      final endPeriod = endIsPM ? 'مساءً' : 'صباحاً';
      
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
      
      final difference = picked.difference(now).inDays;
      if (difference >= -1 && difference <= 90) {
        final scrollPosition = (difference + 1) * 72.w;
        _dateScrollController.animateTo(
          scrollPosition.clamp(0.0, _dateScrollController.position.maxScrollExtent), 
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
 
      body: Column(
        children: [
          _buildPremiumDateHeader(),
          _buildPremiumDateFilter(),
          Expanded(
            child: BlocListener<BookingCubit, BookingState>(
              listener: (context, state) {
                if (state is JoinCallSuccess) {
                  // Navigate to VoiceSessionScreen using the mapped data
                  Navigator.pushNamed(
                    context,
                    RoutesName.voiceSessionScreen,
                    arguments: {
                      'joinResponse': state.response.toJoinSessionResponse(),
                      'sessionId': state.response.data?.callSessionId ?? 0,
                      'teacherName': null, // We can get this from the session card if needed
                      'teacherAvatar': null,
                      'isPrivateCall': false,
                    },
                  );
                } else if (state is BookingError) {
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
                  if (state is BookingLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is BookingSuccess) {
                  var bookings = state.bookings;
                  
                  if (_selectedDate != null) {
                    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate!);
                    bookings = bookings.where((b) => b.date == dateStr).toList();
                  }

                  return RefreshIndicator(
                    onRefresh: () => context.read<BookingCubit>().getBookings(isRefresh: true),
                    color: AppColors.primaryColor,
                    child: bookings.isEmpty 
                        ? SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: SizedBox(
                              height: 0.6.sh,
                              child: _buildEmptyState(),
                            ),
                          )
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.all(20.w),
                            itemCount: bookings.length,
                            itemBuilder: (context, index) {
                              return _SessionCard(
                                session: bookings[index],
                                formattedTime: _formatTo12Hour(bookings[index].startTime),
                                fullTimeRange: _formatFullTimeRange(bookings[index].startTime, bookings[index].endTime),
                              );
                            },
                          ),
                  );
                } else if (state is BookingError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(state.errorModel.getErrorMessage()),
                        SizedBox(height: 16.h),
                        ElevatedButton(
                          onPressed: () => context.read<BookingCubit>().getBookings(isRefresh: true),
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  );
                }
                return const SizedBox.shrink();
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
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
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
                  fontSize: 20.sp,
                  color: const Color(0xFF1E293B),
                  fontFamily: 'Cairo',
                ),
              ),
              Text(
                'جدولة الحجوزات',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: () => _selectDate(context),
            child: Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(15.r),
              ),
              child: Icon(Icons.calendar_month_rounded, color: AppColors.primaryColor, size: 24.sp),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumDateFilter() {
    final now = DateTime.now();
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
                duration: const Duration(milliseconds: 300),
                margin: EdgeInsets.only(right: 12.w, top: 12.h, bottom: 12.h),
                width: 70.w,
                decoration: BoxDecoration(
                  gradient: isSelected 
                    ? LinearGradient(
                        colors: [AppColors.primaryColor, AppColors.primaryColor.withValues(alpha: 0.8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                  color: isSelected ? null : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: isSelected ? Colors.transparent : const Color(0xFFF1F5F9),
                    width: 1.5,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primaryColor.withValues(alpha: 0.4),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          )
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
                        color: isSelected ? Colors.white : const Color(0xFF1E293B),
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final date = now.add(Duration(days: index - 1));
          final isSelected = _selectedDate != null &&
              _selectedDate!.year == date.year &&
              _selectedDate!.month == date.month &&
              _selectedDate!.day == date.day;
          final isToday = date.day == now.day && date.month == now.month && date.year == now.year;

          return GestureDetector(
            onTap: () {
              setState(() {
                if (isSelected) {
                  _selectedDate = null;
                } else {
                  _selectedDate = date;
                }
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: EdgeInsets.only(right: 12.w, top: 12.h, bottom: 12.h),
              width: 60.w,
              decoration: BoxDecoration(
                gradient: isSelected 
                  ? LinearGradient(
                      colors: [AppColors.primaryColor, AppColors.primaryColor.withValues(alpha: 0.8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
                color: isSelected ? null : (isToday ? AppColors.primaryColor.withValues(alpha: 0.05) : Colors.transparent),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: isSelected 
                    ? Colors.transparent 
                    : (isToday ? AppColors.primaryColor.withValues(alpha: 0.3) : const Color(0xFFF1F5F9)),
                  width: 1.5,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primaryColor.withValues(alpha: 0.4),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        )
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
                      color: isSelected ? Colors.white70 : (isToday ? AppColors.primaryColor : AppColors.textSecondaryColor),
                      fontFamily: 'Cairo',
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    date.day.toString(),
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w900,
                      color: isSelected ? Colors.white : (isToday ? AppColors.primaryColor : const Color(0xFF1E293B)),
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
            child: Icon(Icons.calendar_today_outlined,
                size: 64.sp,
                color: const Color(0xFF94A3B8)),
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
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondaryColor),
          ),
          if (_selectedDate != null)
            Padding(
              padding: EdgeInsets.only(top: 24.h),
              child: ElevatedButton(
                onPressed: () => setState(() => _selectedDate = null),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
                ),
                child: const Text('عرض كافة الحجوزات', style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Cairo')),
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
  const _SessionCard({required this.session, required this.formattedTime, required this.fullTimeRange});

  @override
  Widget build(BuildContext context) {
    final isFinished = session.status == 'finished';
    final isActive = session.canJoinNow == true;

    return InkWell(
      onTap: () {
        if (session.teacher != null) {
          final teacherModel = TeacherModelPublic(
            id: session.teacher!.id,
            name: session.teacher!.name,
            photoUrl: session.teacher!.photo,
          );
          Navigator.pushNamed(
            context,
            RoutesName.teacherProfileScreen,
            arguments: {
              'teacher': teacherModel,
              'initialTabIndex': 0,
            },
          );
        }
      },
      borderRadius: BorderRadius.circular(24.r),
      child: Padding(
        padding: EdgeInsets.only(bottom: 24.h),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 75.w,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        formattedTime,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.titleSmall.copyWith(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primaryColor,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        session.date ?? '',
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w900,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Expanded(
                      child: Container(
                        width: 2,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primaryColor.withValues(alpha: 0.5),
                              Colors.transparent,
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
              
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                    border: Border.all(
                      color: isActive ? AppColors.primaryColor.withValues(alpha: 0.3) : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 52.w,
                            height: 52.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isActive ? AppColors.primaryColor.withValues(alpha: 0.1) : Colors.white,
                                width: 2,
                              ),
                              image: DecorationImage(
                                image: (session.teacher?.photo != null)
                                    ? NetworkImage(session.teacher!.photo!)
                                    : const AssetImage('assets/images/default_avatar.png') as ImageProvider,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  session.teacher?.name ?? 'معلم',
                                  style: AppTextStyles.titleSmall.copyWith(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimaryColor,
                                    fontFamily: 'Cairo',
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 4.h),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Row(
                                    children: [
                                      Icon(Icons.video_call_rounded, size: 16.sp, color: AppColors.primaryColor),
                                      SizedBox(width: 4.w),
                                      Text(
                                        'جلسة مباشرة',
                                        style: AppTextStyles.caption.copyWith(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textSecondaryColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _StatusBadgeSmall(
                            label: isActive ? 'متاح الآن' : (isFinished ? 'انتهى' : 'قريباً'),
                            color: isActive 
                                ? AppColors.primaryColor 
                                : (isFinished ? const Color(0xFFF1F5F9) : AppColors.primaryColor.withValues(alpha: 0.1)),
                            textColor: isActive 
                                ? Colors.white 
                                : (isFinished ? const Color(0xFF94A3B8) : AppColors.primaryColor),
                          ),
                        ],
                      ),
                      
                      SizedBox(height: 16.h),
                      
                      Divider(height: 1, color: const Color(0xFFF1F5F9)),
                      
                      SizedBox(height: 12.h),
                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (session.canJoinNow == true)
                            _JoinButtonSmall(onPressed: () {
                              if (session.callSessionId != null) {
                                context.read<BookingCubit>().joinScheduledCall(session.callSessionId!);
                              }
                            })
                          else if (session.status != 'finished')
                            _MetaItem(
                              icon: Icons.timer_outlined,
                              label: '${session.deductedMinutes ?? 30} دقيقة',
                            )
                          else
                            const SizedBox.shrink(),
                          GestureDetector(
                            onTap: () => _showBookingDetails(context, session, fullTimeRange),
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                              decoration: BoxDecoration(
                                color: AppColors.primaryColor.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    'تفاصيل',
                                    style: AppTextStyles.labelSmall.copyWith(
                                      fontSize: 12.sp,
                                      color: AppColors.primaryColor,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  SizedBox(width: 4.w),
                                  Icon(Icons.arrow_forward_ios_rounded, size: 10.sp, color: AppColors.primaryColor),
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
            ],
          ),
        ),
      ),
    );
  }

  void _showBookingDetails(BuildContext context, BookingModel session, String fullTimeRange) {
    bool canCancel = false;
    if (session.date != null && session.startTime != null && session.status == 'scheduled') {
      try {
        final parts = session.startTime!.split(':');
        final dateParts = session.date!.split('-');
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
          if (difference.inMinutes >= 60) {
            canCancel = true;
          }
        }
      } catch (e) {
        debugPrint('Error parsing date for cancel check: $e');
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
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
                            color: AppColors.primaryColor.withValues(alpha: 0.3),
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
                                border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 3),
                                image: DecorationImage(
                                  image: (session.teacher?.photo != null)
                                      ? NetworkImage(session.teacher!.photo!)
                                      : const AssetImage('assets/images/default_avatar.png') as ImageProvider,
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
                                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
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
                            value: session.date ?? '',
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
                            value: '${session.deductedMinutes ?? 30} دقيقة',
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.h),
                            child: const Divider(height: 1, color: Color(0xFFF1F5F9)),
                          ),
                          _DetailRowPremium(
                            icon: Icons.info_outline_rounded,
                            label: 'حالة الحجز',
                            value: session.status == 'scheduled' ? 'مجدولة الآن' : 'منتهية',
                            valueColor: session.status == 'scheduled' ? AppColors.primaryColor : const Color(0xFF94A3B8),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 24.h),

                    if (session.channelName != null)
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
                              child: Icon(Icons.videocam_rounded, color: Colors.white, size: 24.sp),
                            ),
                            SizedBox(width: 16.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'معرف الجلسة',
                                    style: AppTextStyles.labelSmall.copyWith(color: const Color(0xFF94A3B8), fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    session.channelName!,
                                    style: AppTextStyles.bodyMedium.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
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
                    
                    if (session.canJoinNow == true) 
                      _JoinButtonLarge(onPressed: () {
                        if (session.callSessionId != null) {
                          context.read<BookingCubit>().joinScheduledCall(session.callSessionId!);
                        }
                      })
                    else if (session.status != 'finished')
                      _JoinButtonLargeDisabled(onPressed: () {})
                    else 
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE2E8F0),
                          foregroundColor: const Color(0xFF475569),
                          minimumSize: Size(double.infinity, 60.h),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                          elevation: 0,
                        ),
                        child: Text(
                          'إغلاق',
                          style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w800, fontFamily: 'Cairo'),
                        ),
                      ),
                    
                    if (session.status == 'scheduled' && session.canJoinNow != true) ...[
                      SizedBox(height: 12.h),
                      ElevatedButton(
                        onPressed: canCancel ? () => _showCancelConfirmation(context, session) : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          foregroundColor: AppColors.errorColor,
                          minimumSize: Size(double.infinity, 60.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.r),
                            side: BorderSide(color: canCancel ? AppColors.errorColor : Colors.grey.withValues(alpha: 0.3)),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          canCancel ? 'إلغاء الحجز' : 'لا يمكن الإلغاء (متبقي أقل من ساعة)',
                          style: TextStyle(
                            fontSize: 16.sp, 
                            fontWeight: FontWeight.w800, 
                            fontFamily: 'Cairo',
                            color: canCancel ? AppColors.errorColor : Colors.grey,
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
    );
  }

  void _showCancelConfirmation(BuildContext context, BookingModel session) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Text(
          'تأكيد إلغاء الحجز',
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
            color: AppColors.textPrimaryColor,
          ),
        ),
        content: Text(
          'هل أنت متأكد من رغبتك في إلغاء الحجز مع المعلم ${session.teacher?.name ?? 'المعلم'}؟',
          style: AppTextStyles.bodyMedium.copyWith(
            fontFamily: 'Cairo',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'تراجع',
              style: TextStyle(
                color: AppColors.textSecondaryColor,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Implement actual cancel call to BookingCubit here
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close bottom sheet
              
              // Simulate success to test UI
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('تم إلغاء الحجز بنجاح', style: TextStyle(fontFamily: 'Cairo')),
                  backgroundColor: AppColors.successColor,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
            ),
            child: Text(
              'تأكيد الإلغاء',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailSmallCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _DetailSmallCard({required this.icon, required this.label, required this.value, required this.color});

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
          Text(label, style: AppTextStyles.bodySmall.copyWith(color: const Color(0xFF64748B))),
          SizedBox(height: 4.h),
          Text(value, style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w900, fontSize: 11.sp, fontFamily: 'Cairo')),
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

  const _DetailRowPremium({required this.icon, required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF94A3B8), size: 22.sp),
        SizedBox(width: 12.w),
        Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF64748B), fontWeight: FontWeight.w600, fontFamily: 'Cairo'),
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
        children: points.map((p) => Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: EdgeInsets.only(top: 8.h),
                width: 6.w,
                height: 6.w,
                decoration: BoxDecoration(color: AppColors.primaryColor, shape: BoxShape.circle),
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
        )).toList(),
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
          elevation: 0,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.videocam_rounded, size: 24.sp),
            SizedBox(width: 12.w),
            Text(
              'دخول الجلسة الآن',
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w900, fontFamily: 'Cairo'),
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
            Icon(Icons.videocam_off_rounded, size: 24.sp, color: const Color(0xFF94A3B8)),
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

class _JoinButtonSmall extends StatelessWidget {
  final VoidCallback onPressed;
  const _JoinButtonSmall({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
          minimumSize: Size(120.w, 36.h),
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
          elevation: 0,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.videocam_rounded, size: 16.sp),
            SizedBox(width: 8.w),
            Text(
              'دخول الجلسة',
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w900, fontFamily: 'Cairo'),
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
