import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:lottie/lottie.dart';
import 'package:wrattel/features/teacher/logic/teacher_cubit.dart';
import 'package:wrattel/features/booking/logic/booking_cubit.dart';
import 'package:wrattel/features/booking/logic/booking_state.dart';

import '../../../core/routing/routes_name.dart';
import '../../../core/theme/app_colors.dart';

import 'package:wrattel/features/teacher/data/models/teachers_response.dart';

import '../../home/logic/home_cubit.dart';
import '../../home/logic/home_state.dart';


class TeacherProfileScreen extends StatefulWidget {
  final TeacherModelPublic teacher;
  final int initialTabIndex;

  const TeacherProfileScreen({
    super.key,
    required this.teacher,
    this.initialTabIndex = 0,
  });

  @override
  State<TeacherProfileScreen> createState() => _TeacherProfileScreenState();
}

class _TeacherProfileScreenState extends State<TeacherProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _scrollController;
  DateTime? _selectedDay;
  DateTime _focusedDay = DateTime.now();

  // Mock available time slots for selected date
  final Map<DateTime, List<TimeSlot>> _availableSlots = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTabIndex,
    );
    _scrollController = ScrollController();
    
    _tabController.addListener(() {
      setState(() {});
      if (_tabController.indexIsChanging) {
        _scrollController.animateTo(0,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
        
        if (_tabController.index == 1) {
          context.read<BookingCubit>().getTeacherAvailableSlots(teacherId: widget.teacher.id ?? 0);
        }
      }
    });

    if (widget.initialTabIndex == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<BookingCubit>().getTeacherAvailableSlots(teacherId: widget.teacher.id ?? 0);
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: NestedScrollView(
        controller: _scrollController,
        physics: const BouncingScrollPhysics(),
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverAppBarDelegate(
                minHeight: 360.h,
                maxHeight: 360.h,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildTeacherPinnedHeader(),
                    _buildTabBar(),
                  ],
                ),
              ),
            ),
          ];
        },
        body: MultiBlocListener(
          listeners: [
            BlocListener<BookingCubit, BookingState>(
              listener: (context, state) {
                if (state is TeacherSlotsSuccess) {
                  _availableSlots.clear();
                  state.calendar.forEach((dateStr, slots) {
                    final date = DateTime.parse(dateStr);
                    final normalizedDate = DateTime(date.year, date.month, date.day);
                    _availableSlots[normalizedDate] = slots
                        .map((s) => TimeSlot(
                              id: s.id ?? 0,
                              startTime: _formatTime(s.startTime ?? ''),
                              endTime: _formatTime(s.endTime ?? ''),
                              isBooked: s.isBooked == 1,
                            ))
                        .toList();
                  });
                  setState(() {});
                } else if (state is BookSlotSuccess) {
                  _showBookingSuccessDialog(context, state.response.message ?? 'تم الحجز بنجاح');
                  context.read<BookingCubit>().getTeacherAvailableSlots(teacherId: widget.teacher.id ?? 0);
                } else if (state is BookingError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.errorModel.message ?? 'حدث خطأ ما'),
                      backgroundColor: AppColors.errorColor,
                    ),
                  );
                }
              },
            ),
            
          ],
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildAboutTab(),
              _buildBookingsTab(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _tabController.index == 0 ? _buildBottomBookingBar() : null,
    );
  }

  Widget _buildTeacherPinnedHeader() {
    return Container(
      height: 250.h,
      child: Stack(
        children: [
          // Gradient Background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryColor,
                  AppColors.greenLight,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Decorative Pattern
          Positioned(
            right: -50.w,
            top: -50.h,
            child: Container(
              width: 200.w,
              height: 200.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          // Buttons Row with SafeArea
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.arrow_back_ios_new_rounded,
                          color: Colors.white, size: 18.sp),
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  BlocBuilder<TeacherCubit, TeacherState>(
                    builder: (context, state) {
                      final cubit = context.read<TeacherCubit>();
                      final isFav = cubit.isFavorite(widget.teacher.id ?? 0);
                      return IconButton(
                        icon: Container(
                          padding: EdgeInsets.all(8.w),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isFav ? AppColors.errorColor : Colors.white,
                            size: 20.sp,
                          ),
                        ),
                        onPressed: () =>
                            cubit.toggleFavorite(widget.teacher.id ?? 0),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          // Teacher Info
          Positioned(
            bottom: 20.h,
            left: 0,
            right: 0,
            child: Column(
              children: [
                // Profile Image
                Container(
                  width: 75.w,
                  height: 75.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3.w),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                    image: DecorationImage(
                      image: widget.teacher.photoUrl != null
                          ? NetworkImage(widget.teacher.photoUrl!)
                          : const AssetImage('assets/images/default_avatar.png')
                              as ImageProvider,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                // Name
                Text(
                  widget.teacher.name ?? '',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    fontFamily: 'Cairo',
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 6.h),
                // Status Badge
                _buildStatusBadge(),
                SizedBox(height: 12.h),
                // Call Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildCallButton(
                      icon: Icons.videocam_rounded,
                      label: 'فيديو',
                      color: Colors.white,
                      onPressed: () {
                        context.read<HomeCubit>().startCall(
                          teacherId: widget.teacher.id ?? 0,
                          teacherName: widget.teacher.name,
                          teacherPhoto: widget.teacher.photoUrl,
                          isVideo: true,
                        );
                      },
                    ),
                    SizedBox(width: 12.w),
                    _buildCallButton(
                      icon: Icons.call_rounded,
                      label: 'صوت',
                      color: Colors.white,
                      onPressed: () {
                        context.read<HomeCubit>().startCall(
                          teacherId: widget.teacher.id ?? 0,
                          teacherName: widget.teacher.name,
                          teacherPhoto: widget.teacher.photoUrl,
                          isVideo: false,
                        );
                      },
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                // Rating
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded,
                          color: Colors.amber, size: 14.sp),
                      SizedBox(width: 4.w),
                      Text(
                        '4.5', // Default or real rating if available
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Text(
                        '(245 تقييم)',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 10.sp,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    bool isOnline = widget.teacher.isOnline ?? false;
    Color statusColor = isOnline ? AppColors.successColor : Colors.grey;
    String statusText = isOnline ? 'نشط الآن' : 'غير متصل';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8.w,
            height: 8.w,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: statusColor.withValues(alpha: 0.5),
                  blurRadius: 4,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
          SizedBox(width: 6.w),
          Text(
            statusText,
            style: TextStyle(
              color: Colors.white,
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCallButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18.sp),
            SizedBox(width: 8.w),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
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
          gradient: LinearGradient(
            colors: [AppColors.primaryColor, AppColors.greenLight],
          ),
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryColor.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.textSecondaryColor,
        labelStyle: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14.sp,
          fontFamily: 'Cairo',
        ),
        unselectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14.sp,
          fontFamily: 'Cairo',
        ),
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        tabs: const [
          Tab(text: 'عن المعلم'),
          Tab(text: 'الحجوزات'),
        ],
      ),
    );
  }

  Widget _buildAboutTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 16.h),
          _buildStatsSection(),
          SizedBox(height: 24.h),
          _buildBioSection(),
          SizedBox(height: 24.h),
          _buildSpecialtiesSection(),
          SizedBox(height: 24.h),
          _buildCertificationsSection(),
          SizedBox(height: 24.h),
          _buildReviewsSection(),
          SizedBox(height: 20.h),
        ],
      ),
    );
  }

  Widget _buildBottomBookingBar() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: ElevatedButton(
          onPressed: () {
            _tabController.animateTo(1);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            foregroundColor: Colors.white,
            minimumSize: Size(double.infinity, 56.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            elevation: 8,
            shadowColor: AppColors.primaryColor.withValues(alpha: 0.4),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.calendar_month_rounded, size: 22.sp),
              SizedBox(width: 12.w),
              Text(
                'حجز موعد الآن',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    return Row(
      children: [
        _buildStatCard('الطلاب', '350+', Icons.people_alt_rounded,
            AppColors.primaryColor),
        SizedBox(width: 12.w),
        _buildStatCard(
            'الحصص', '${widget.teacher.profileData?.minutes ?? 0}', Icons.video_call_rounded, Colors.orange),
        SizedBox(width: 12.w),
        _buildStatCard('الخبرة', '${widget.teacher.experienceYears ?? 0} سنوات', Icons.workspace_premium_rounded,
            Colors.purple),
      ],
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: color.withValues(alpha: 0.1)),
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
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20.sp),
            ),
            SizedBox(height: 8.h),
            Text(
              value,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimaryColor,
                fontFamily: 'Cairo',
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.sp,
                color: AppColors.textSecondaryColor,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBioSection() {
    return Container(
      padding: EdgeInsets.all(20.w),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded,
                  color: AppColors.primaryColor, size: 20.sp),
              SizedBox(width: 8.w),
              Text(
                'نبذة عن المعلم',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryColor,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            widget.teacher.about ?? 'لا توجد نبذة حالياً',
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.textSecondaryColor,
              height: 1.8,
              fontFamily: 'Cairo',
            ),
          ),
          SizedBox(height: 16.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              _buildInfoChip(Icons.flag_rounded, widget.teacher.country ?? 'غير محدد'),
              _buildInfoChip(Icons.language_rounded, widget.teacher.languages?.join('، ') ?? 'العربية'),
              _buildInfoChip(Icons.menu_book_rounded, 'حفص عن عاصم'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.primaryColor.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.primaryColor, size: 14.sp),
          SizedBox(width: 6.w),
          Text(
            text,
            style: TextStyle(
              fontSize: 11.sp,
              color: AppColors.primaryColor,
              fontWeight: FontWeight.bold,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecialtiesSection() {
    return Container(
      padding: EdgeInsets.all(20.w),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.stars_rounded,
                  color: AppColors.primaryColor, size: 20.sp),
              SizedBox(width: 8.w),
              Text(
                'التخصصات',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryColor,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          if (widget.teacher.applicationData?.tracks != null &&
              widget.teacher.applicationData!.tracks!.isNotEmpty)
            ...widget.teacher.applicationData!.tracks!.map((track) => Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.primaryColor.withValues(alpha: 0.1),
                              AppColors.greenLight.withValues(alpha: 0.05),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Icon(Icons.auto_stories_rounded,
                            color: AppColors.primaryColor, size: 18.sp),
                      ),
                      SizedBox(width: 12.w),
                      Text(
                        track.name ?? '',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimaryColor,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ],
                  ),
                ))
          else
            Text(
              'لا توجد تخصصات مسجلة حالياً',
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.textSecondaryColor,
                fontFamily: 'Cairo',
              ),
            ),
        ],
      ),
    );

  }

  Widget _buildCertificationsSection() {
    return Container(
      padding: EdgeInsets.all(20.w),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified_rounded,
                  color: AppColors.primaryColor, size: 20.sp),
              SizedBox(width: 8.w),
              Text(
                'الشهادات والإجازات',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryColor,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          _buildCertificationItem(
            'إجازة في رواية حفص عن عاصم',
            'الأزهر الشريف - 2016',
          ),
          _buildCertificationItem(
            'دبلوم التجويد والقراءات',
            'معهد القراءات - 2018',
          ),
          _buildCertificationItem(
            'شهادة في طرق التدريس الحديثة',
            'جامعة الملك سعود - 2020',
          ),
        ],
      ),
    );
  }

  Widget _buildCertificationItem(String title, String issuer) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.primaryColor.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.emoji_events_rounded,
                color: AppColors.primaryColor, size: 16.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimaryColor,
                    fontFamily: 'Cairo',
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  issuer,
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: AppColors.textSecondaryColor,
                    fontFamily: 'Cairo',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsSection() {
    return Container(
      padding: EdgeInsets.all(20.w),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.rate_review_rounded,
                      color: AppColors.primaryColor, size: 20.sp),
                  SizedBox(width: 8.w),
                  Text(
                    'آراء الطلاب',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimaryColor,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () {},
                child: Text(
                  'عرض الكل',
                  style: TextStyle(
                    color: AppColors.primaryColor,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
            ],
          ),
        
        SizedBox(height: 16.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              _buildReviewItem(
                'محمد أحمد',
                5.0,
                'معلم ممتاز، شرحه واضح ومبسط. استفدت كثيراً من حصصه في تحسين تلاوتي.',
                '3 أيام',
              ),
              _buildReviewItem(
                'فاطمة علي',
                4.5,
                'أسلوب تعليمي رائع وصبور جداً مع الطلاب. أنصح به بشدة.',
                'أسبوع',
              ),
              _buildReviewItem(
                'عبدالله عمر',
                4.8,
                'طريقة شرح مميزة وتفاعلية. أنصح الجميع بالحجز معه.',
                'أسبوعين',
              ),
            ],
          ),
        ),
      ],
      ),
    );
  }

  Widget _buildReviewItem(
      String name, double rating, String comment, String time) {
    return Container(
      width: 280.w,
      margin: EdgeInsets.only(left: 12.w),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 16.r,
                    backgroundColor: AppColors.primaryColor.withOpacity(0.1),
                    child: Text(
                      name[0],
                      style: TextStyle(
                        color: AppColors.primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimaryColor,
                          fontFamily: 'Cairo',
                        ),
                      ),
                      Row(
                        children: [
                          Icon(Icons.star_rounded,
                              color: Colors.amber, size: 12.sp),
                          SizedBox(width: 2.w),
                          Text(
                            '$rating',
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: AppColors.textSecondaryColor,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              Text(
                'منذ $time',
                style: TextStyle(
                  fontSize: 10.sp,
                  color: AppColors.textSecondaryColor,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            comment,
            style: TextStyle(
              fontSize: 11.sp,
              color: AppColors.textSecondaryColor,
              height: 1.6,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingsTab() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 8.h),
          _buildCalendar(),
          SizedBox(height: 24.h),
          if (_selectedDay != null) _buildTimeSlots(),
          if (_selectedDay == null)
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: AppColors.primaryColor.withValues(alpha: 0.1)),
              ),
              child: Column(
                children: [
                  Icon(Icons.touch_app_rounded,
                      color: AppColors.primaryColor.withValues(alpha: 0.3),
                      size: 40.sp),
                  SizedBox(height: 12.h),
                  Text(
                    'رجاءً اختر يوماً من التقويم لعرض المواعيد المتاحة',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.textSecondaryColor,
                      fontSize: 13.sp,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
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
          TableCalendar(
            firstDay: DateTime(2024, 1, 1),
            lastDay: DateTime.now().add(const Duration(days: 365 * 5)),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onPageChanged: (focusedDay) {
              setState(() {
                _focusedDay = focusedDay;
              });
            },
            locale: 'ar',
            calendarFormat: CalendarFormat.month,
            startingDayOfWeek: StartingDayOfWeek.saturday,
            rowHeight: 38.h,
            daysOfWeekHeight: 24.h,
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
                color: AppColors.primaryColor.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryColor, AppColors.greenLight],
                ),
                shape: BoxShape.circle,
              ),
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
                color: AppColors.textPrimaryColor,
                fontWeight: FontWeight.bold,
                fontFamily: 'Cairo',
                fontSize: 12.sp,
              ),
              cellMargin: EdgeInsets.all(4.w),
              cellPadding: EdgeInsets.all(6.w),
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
    final monthNames = [
      'يناير', 'فبراير', 'مارس', 'إبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Previous Month Button
        IconButton(
          icon: Icon(Icons.chevron_right_rounded, 
              color: AppColors.primaryColor, size: 24.sp),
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
        // Month and Year Display (Clickable)
        Expanded(
          child: GestureDetector(
            onTap: () => _showMonthYearPicker(),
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
        // Next Month Button
        IconButton(
          icon: Icon(Icons.chevron_left_rounded, 
              color: AppColors.primaryColor, size: 24.sp),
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
              // Handle Bar
              SizedBox(height: 12.h),
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              // Header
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
              // Content
              Expanded(
                child: Row(
                  children: [
                    // Months List
                    Expanded(
                      child: _buildMonthsList(),
                    ),
                    Container(
                      width: 1,
                      color: Colors.grey[200],
                    ),
                    // Years List
                    Expanded(
                      child: _buildYearsList(),
                    ),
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
    final monthNames = [
      'يناير', 'فبراير', 'مارس', 'إبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: 12,
      itemBuilder: (context, index) {
        final isSelected = _focusedDay.month == index + 1;
        return GestureDetector(
          onTap: () {
            setState(() {
              _focusedDay = DateTime(
                _focusedDay.year,
                index + 1,
                1,
              );
            });
            Navigator.pop(context);
          },
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
            padding: EdgeInsets.symmetric(vertical: 12.h),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? LinearGradient(
                      colors: [AppColors.primaryColor, AppColors.greenLight],
                    )
                  : null,
              color: isSelected ? null : Colors.transparent,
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
    final years = List.generate(5, (index) => currentYear + index);

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: years.length,
      itemBuilder: (context, index) {
        final year = years[index];
        final isSelected = _focusedDay.year == year;
        return GestureDetector(
          onTap: () {
            setState(() {
              _focusedDay = DateTime(
                year,
                _focusedDay.month,
                1,
              );
            });
            Navigator.pop(context);
          },
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
            padding: EdgeInsets.symmetric(vertical: 12.h),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? LinearGradient(
                      colors: [AppColors.primaryColor, AppColors.greenLight],
                    )
                  : null,
              color: isSelected ? null : Colors.transparent,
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

  Widget _buildTimeSlots() {
    if (_selectedDay == null) return const SizedBox();
    final normalizedSelectedDay = DateTime(
      _selectedDay!.year,
      _selectedDay!.month,
      _selectedDay!.day,
    );
    final allSlots = _availableSlots[normalizedSelectedDay] ?? [];
    final slots = allSlots; // Show all but disable booked ones

    return Container(
      padding: EdgeInsets.all(20.w),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.access_time_rounded,
                  color: AppColors.primaryColor, size: 20.sp),
              SizedBox(width: 8.w),
              Text(
                'المواعيد المتاحة',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryColor,
                  fontFamily: 'Cairo',
                ),
              ),
              const Spacer(),
              if (context.watch<BookingCubit>().state is TeacherSlotsLoading)
                SizedBox(
                  width: 16.w,
                  height: 16.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
                  ),
                ),
            ],
          ),
          SizedBox(height: 16.h),
          if (slots.isEmpty && context.read<BookingCubit>().state is! TeacherSlotsLoading)
            SizedBox(
              width: double.infinity,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 32.h),
                child: Column(
                  children: [
                    Icon(Icons.event_busy_rounded,
                        color: Colors.grey[300], size: 48.sp),
                    SizedBox(height: 12.h),
                    Text(
                      'لا توجد مواعيد متاحة في هذا اليوم',
                      style: TextStyle(
                        color: AppColors.textSecondaryColor,
                        fontSize: 13.sp,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: slots.map((slot) => _buildTimeSlotCard(slot)).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildTimeSlotCard(TimeSlot slot) {
    return GestureDetector(
      onTap: slot.isBooked ? null : () => _showBookingConfirmation(slot),
      child: Container(
        width: (MediaQuery.of(context).size.width - 88.w) / 2,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          gradient: slot.isBooked
              ? null
              : LinearGradient(
                  colors: [
                    AppColors.primaryColor.withValues(alpha: 0.05),
                    AppColors.greenLight.withValues(alpha: 0.02),
                  ],
                ),
          color: slot.isBooked ? Colors.grey[100] : null,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
              color: slot.isBooked
                  ? Colors.grey[300]!
                  : AppColors.primaryColor.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: slot.isBooked
                        ? Colors.grey[300]
                        : AppColors.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    slot.isBooked ? Icons.lock_rounded : Icons.schedule_rounded,
                    color: slot.isBooked ? Colors.grey[600] : AppColors.primaryColor,
                    size: 16.sp,
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    slot.isBooked ? 'محجوز' : 'متاح',
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                      color: slot.isBooked
                          ? Colors.grey[500]
                          : AppColors.primaryColor,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Text(
              '${slot.startTime} - ${slot.endTime}',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: slot.isBooked
                    ? Colors.grey[600]
                    : AppColors.textPrimaryColor,
                fontFamily: 'Cairo',
              ),
            ),
            SizedBox(height: 12.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 8.h),
              decoration: BoxDecoration(
                gradient: slot.isBooked
                    ? null
                    : LinearGradient(
                        colors: [AppColors.primaryColor, AppColors.greenLight],
                      ),
                color: slot.isBooked ? Colors.grey[200] : null,
                borderRadius: BorderRadius.circular(10.r),
                boxShadow: slot.isBooked
                    ? null
                    : [
                        BoxShadow(
                          color: AppColors.primaryColor.withValues(alpha: 0.2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: Text(
                slot.isBooked ? 'غير متاح' : 'احجز الآن',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: slot.isBooked ? Colors.grey[500] : Colors.white,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showBookingConfirmation(TimeSlot slot) {
    final bookingCubit = context.read<BookingCubit>();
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
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.event_available_rounded,
                    color: AppColors.primaryColor,
                    size: 32.sp,
                  ),
                ),
                SizedBox(height: 16.h),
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
                  'هل تود تأكيد حجز موعد مع ${widget.teacher.name}؟',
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
                        '${_selectedDay!.year}-${_selectedDay!.month}-${_selectedDay!.day}',
                      ),
                      Divider(height: 24.h, color: Colors.grey[200]),
                      _buildConfirmationRow(
                        Icons.schedule_rounded,
                        'الوقت',
                        '${slot.startTime} - ${slot.endTime}',
                      ),
                    ],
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
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context); // Close sheet
                          bookingCubit.bookSlot(slot.id);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                          foregroundColor: Colors.white,
                          minimumSize: Size(double.infinity, 54.h),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16.r)),
                          elevation: 0,
                        ),
                        child: BlocBuilder<BookingCubit, BookingState>(
                          builder: (context, state) {
                            if (state is BookSlotLoading) {
                              return const CircularProgressIndicator(
                                  color: Colors.white);
                            }
                            return Text(
                              'تأكيد الحجز الآن',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Cairo',
                              ),
                            );
                          },
                        ),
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
            fontSize: 13.sp,
            color: AppColors.textSecondaryColor,
            fontFamily: 'Cairo',
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.sp,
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28.r)),
        elevation: 0,
        backgroundColor: Colors.transparent,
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
                height: 150.h,
                child: Lottie.asset(
                  'assets/lottie/loading.json',
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'تم تأكيد الحجز!',
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w900,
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
                  height: 1.5,
                ),
              ),
              SizedBox(height: 32.h),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                  minimumSize: Size(double.infinity, 54.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  elevation: 4,
                  shadowColor: AppColors.primaryColor.withValues(alpha: 0.4),
                ),
                child: Text(
                  'تم',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              TextButton(
                onPressed: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    RoutesName.layoutScreen,
                    (route) => false,
                    arguments: 2,
                  );
                },
                child: Text(
                  'عرض حجوزاتي',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.textSecondaryColor,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class TimeSlot {
  final int id;
  final String startTime;
  final String endTime;
  final bool isBooked;

  TimeSlot({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.isBooked,
  });
}

String _formatTime(String time) {
  if (time.isEmpty) return '';
  try {
    final parts = time.split(':');
    int hour = int.parse(parts[0]);
    final minute = parts[1];
    final period = hour >= 12 ? 'م' : 'ص';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    return '$hour:$minute $period';
  } catch (e) {
    return time;
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate({
    required this.child,
    required this.minHeight,
    required this.maxHeight,
  });

  final Widget child;
  final double minHeight;
  final double maxHeight;

  @override
  double get minExtent => minHeight;
  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox.expand(
      child: Container(
        color: const Color(0xFFF8FAFC),
        child: child,
      ),
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}