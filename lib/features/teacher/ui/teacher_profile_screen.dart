import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:wrattel/features/teacher/logic/teacher_cubit.dart';
import 'package:wrattel/features/booking/logic/booking_cubit.dart';
import 'package:wrattel/features/booking/logic/booking_state.dart';
import '../../../core/routing/routes_name.dart';
import '../../../core/theme/app_colors.dart';
import 'package:wrattel/features/teacher/data/models/teachers_response.dart';
import '../../home/logic/home_cubit.dart';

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
      if (!_tabController.indexIsChanging) {
        setState(() {});
        // Ensure scroll resets when switching tabs
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutQuart,
          );
        }

        if (_tabController.index == 1) {
          context.read<BookingCubit>().getTeacherAvailableSlots(
            teacherId: widget.teacher.id ?? 0,
          );
        }
      }
    });

    if (widget.initialTabIndex == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<BookingCubit>().getTeacherAvailableSlots(
          teacherId: widget.teacher.id ?? 0,
        );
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
                minHeight: 400.h,
                maxHeight: 400.h,
                child: Container(
                  color: AppColors.surfaceColor,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [_buildTeacherMinimalHeader(), _buildTabBar()],
                  ),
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
                    final normalizedDate = DateTime(
                      date.year,
                      date.month,
                      date.day,
                    );
                    _availableSlots[normalizedDate] = slots
                        .map(
                          (s) => TimeSlot(
                            id: s.id ?? 0,
                            startTime: _formatTime(s.startTime ?? ''),
                            endTime: _formatTime(s.endTime ?? ''),
                            isBooked: s.isBooked == 1,
                          ),
                        )
                        .toList();
                  });
                  setState(() {});
                } else if (state is BookSlotSuccess) {
                  _showBookingSuccessDialog(
                    context,
                    state.response.message ?? 'تم الحجز بنجاح',
                  );
                  context.read<BookingCubit>().getTeacherAvailableSlots(
                    teacherId: widget.teacher.id ?? 0,
                  );
                } else if (state is BookingError) {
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
              },
            ),
          ],
          child: TabBarView(
            controller: _tabController,
            children: [_buildAboutTab(), _buildBookingsTab()],
          ),
        ),
      ),
      bottomNavigationBar: _tabController.index == 0
          ? _buildBottomBookingBar()
          : null,
    );
  }

  Widget _buildTeacherMinimalHeader() {
    return Container(
      padding: EdgeInsets.only(bottom: 20.h),
      decoration: BoxDecoration(
        color: AppColors.primaryColor,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16.r),
          bottomRight: Radius.circular(16.r),
        ),
      ),
      child: Column(
        children: [
          // Navigation & Favorite
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 8.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildHeaderAction(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: () => Navigator.pop(context),
                  ),
                  BlocBuilder<TeacherCubit, TeacherState>(
                    builder: (context, state) {
                      final cubit = context.read<TeacherCubit>();
                      final isFav = cubit.isFavorite(widget.teacher.id ?? 0);
                      return _buildHeaderAction(
                        icon: isFav
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        iconColor: isFav ? Colors.redAccent : Colors.white,
                        onTap: () =>
                            cubit.toggleFavorite(widget.teacher.id ?? 0),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          Column(
            children: [
              // Profile Photo - Minimal
              Container(
                width: 70.w,
                height: 70.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: ClipOval(
                  child: widget.teacher.photoUrl != null
                      ? Image.network(
                          widget.teacher.photoUrl!,
                          fit: BoxFit.cover,
                        )
                      : Image.asset(
                          'assets/images/default_avatar.jpg',
                          fit: BoxFit.cover,
                        ),
                ),
              ),
              SizedBox(height: 10.h),
              Text(
                widget.teacher.name ?? '',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,

                  fontFamily: 'Cairo',
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
              ),
              SizedBox(height: 4.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildStatusDot(widget.teacher.isOnline == true),
                  SizedBox(width: 8.w),
                  Text(
                    widget.teacher.isOnline == true ? 'متصل الآن' : 'غير متصل',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 11.sp,
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    '•  ${widget.teacher.country ?? 'EG'}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 11.sp,
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              // Call Actions - Simplified
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildCallButtonMinimal(
                    icon: Icons.videocam_rounded,
                    label: 'اتصال فيديو',
                    onTap: () => _handleCall(true),
                    isPrimary: true,
                  ),
                  SizedBox(width: 12.w),
                  _buildCallButtonMinimal(
                    icon: Icons.call_rounded,
                    label: 'اتصال صوتي',
                    onTap: () => _handleCall(false),
                    isPrimary: false,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusDot(bool isOnline) {
    return Container(
      width: 8.w,
      height: 8.w,
      decoration: BoxDecoration(
        color: isOnline ? AppColors.successColor : Colors.grey[400],
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildCallButtonMinimal({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool isPrimary,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isPrimary
              ? Colors.white
              : Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16.sp,
              color: isPrimary ? AppColors.primaryColor : Colors.white,
            ),
            SizedBox(width: 8.w),
            Text(
              label,
              style: TextStyle(
                color: isPrimary ? AppColors.primaryColor : Colors.white,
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

  Widget _buildHeaderAction({
    required IconData icon,
    Color iconColor = Colors.white,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white.withValues(alpha: 0.15),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          padding: EdgeInsets.all(10.w),
          child: Icon(icon, color: iconColor, size: 20.sp),
        ),
      ),
    );
  }

  Widget _buildMiniBadge({
    required String text,
    required Color color,
    bool dot = false,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 6.w,
              height: 6.w,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            SizedBox(width: 6.w),
          ],
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 10.sp,
              fontWeight: FontWeight.w800,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedHeaderAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color color,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.15),
              width: 1,
            ),
            boxShadow: [
              if (color != Colors.white.withValues(alpha: 0.1))
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 18.sp),
              SizedBox(width: 10.w),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13.sp,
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

  Widget _buildPremiumCallButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primaryColor, size: 20.sp),
            SizedBox(width: 8.w),
            Text(
              label,
              style: TextStyle(
                color: AppColors.primaryColor,
                fontSize: 13.sp,
                fontWeight: FontWeight.w800,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleCall(bool isVideo) {
    context.read<HomeCubit>().startCall(
      teacherId: widget.teacher.id ?? 0,
      teacherName: widget.teacher.name,
      teacherPhoto: widget.teacher.photoUrl,
      isVideo: isVideo,
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: EdgeInsets.only(left: 20.w, right: 20.w, top: 10.h, bottom: 0),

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
      key: const PageStorageKey('about_tab'),
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 4.h),
          _buildPremiumStatsSection(),
          if (widget.teacher.applicationData?.videoPath != null) ...[
            SizedBox(height: 24.h),
            _buildVideoIntroSection(),
          ],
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

  Widget _buildPremiumStatsSection() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 20.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildSimpleStatItem(
                label: 'الطلاب',
                value: '${widget.teacher.studentsCount ?? 0}+',
                icon: Icons.people_outline_rounded,
              ),
              _buildStatDivider(),
              _buildSimpleStatItem(
                label: 'الحصص',
                value: '${widget.teacher.sessionsCount ?? 0}',
                icon: Icons.play_lesson_outlined,
              ),
              _buildStatDivider(),
              _buildSimpleStatItem(
                label: 'الخبرة',
                value: '${widget.teacher.experienceYears ?? 0} سنة',
                icon: Icons.stars_outlined,
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 24.w),
            child: const Divider(height: 1, color: Color(0xFFF1F5F9)),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildSimpleStatItem(
                label: 'الدقائق',
                value: '${widget.teacher.profileData?.minutes ?? 0}',
                icon: Icons.timer_outlined,
              ),
              _buildStatDivider(),
              _buildSimpleStatItem(
                label: 'المكالمات',
                value: '${widget.teacher.callsCount ?? 0}',
                icon: Icons.phone_outlined,
              ),
              _buildStatDivider(),
              _buildSimpleStatItem(
                label: 'المواعيد',
                value: '${widget.teacher.slotsCount ?? 0}',
                icon: Icons.event_available_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSimpleStatItem({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppColors.primaryColor, size: 20.sp),
          SizedBox(height: 8.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimaryColor,
              fontFamily: 'Cairo',
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.sp,
              color: AppColors.textSecondaryColor,
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatDivider() {
    return Container(height: 30.h, width: 1, color: const Color(0xFFF1F5F9));
  }

  Widget _buildVideoIntroSection() {
    return Container(
      padding: EdgeInsets.all(24.w),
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
                  color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.play_circle_outline_rounded,
                  color: const Color(0xFFEF4444),
                  size: 18.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                'الفيديو التعريفي',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimaryColor,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          GestureDetector(
            onTap: () {
              // Open video player logic here
            },
            child: Container(
              height: 160.h,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.r),
                image: DecorationImage(
                  image: widget.teacher.photoUrl != null
                      ? NetworkImage(widget.teacher.photoUrl!)
                      : const AssetImage('assets/images/default_avatar.jpg')
                            as ImageProvider,
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    Colors.black.withValues(alpha: 0.3),
                    BlendMode.darken,
                  ),
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.5),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 40.sp,
                    ),
                  ),
                  Positioned(
                    bottom: 12.h,
                    right: 12.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        'عرض الفيديو',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10.sp,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBioSection() {
    return Container(
      padding: EdgeInsets.all(24.w),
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
                  Icons.info_outline_rounded,
                  color: AppColors.primaryColor,
                  size: 18.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                'نبذة عن المعلم',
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
          Text(
            widget.teacher.about ?? 'لا توجد نبذة حالياً',
            style: TextStyle(
              fontSize: 14.sp,
              color: AppColors.textSecondaryColor.withValues(alpha: 0.8),
              height: 1.8,
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 20.h),
          Wrap(
            spacing: 10.w,
            runSpacing: 10.h,
            children: [
              _buildModernInfoChip(
                Icons.flag_rounded,
                widget.teacher.country ?? 'غير محدد',
              ),
              _buildModernInfoChip(
                Icons.language_rounded,
                widget.teacher.languages?.join('، ') ?? 'العربية',
              ),
              if (widget.teacher.qualification != null ||
                  widget.teacher.applicationData?.qualification != null)
                _buildModernInfoChip(
                  Icons.school_rounded,
                  widget.teacher.qualification ??
                      widget.teacher.applicationData!.qualification!,
                ),
              if (widget.teacher.profileData?.salary != null)
                _buildModernInfoChip(
                  Icons.payments_rounded,
                  '${widget.teacher.profileData!.salary} / ساعة',
                ),
              if (widget.teacher.applicationData?.ijazasText != null &&
                  widget.teacher.applicationData!.ijazasText!.isNotEmpty)
                _buildModernInfoChip(
                  Icons.menu_book_rounded,
                  widget.teacher.applicationData!.ijazasText!,
                ),
              if (widget.teacher.applicationData?.onlineExperience != null &&
                  widget.teacher.applicationData!.onlineExperience!.isNotEmpty)
                _buildModernInfoChip(
                  Icons.laptop_chromebook_rounded,
                  widget.teacher.applicationData!.onlineExperience!,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModernInfoChip(IconData icon, String text) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.dividerColor.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColors.dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.textSecondaryColor, size: 16.sp),
          SizedBox(width: 8.w),
          Text(
            text,
            style: TextStyle(
              fontSize: 12.sp,
              color: AppColors.textPrimaryColor,
              fontWeight: FontWeight.w700,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpecialtiesSection() {
    return Container(
      padding: EdgeInsets.all(24.w),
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
                  color: const Color(0xFFFF9F66).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.stars_rounded,
                  color: const Color(0xFFFF9F66),
                  size: 18.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                'التخصصات',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimaryColor,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          if (widget.teacher.specialties != null &&
              widget.teacher.specialties!.isNotEmpty)
            Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children: widget.teacher.specialties!
                  .map((specialty) => _buildSpecialtyCard(specialty.name ?? ''))
                  .toList(),
            )
          else if (widget.teacher.applicationData?.tracks != null &&
              widget.teacher.applicationData!.tracks!.isNotEmpty)
            Wrap(
              spacing: 10.w,
              runSpacing: 10.h,
              children: widget.teacher.applicationData!.tracks!
                  .map((track) => _buildSpecialtyCard(track.name ?? ''))
                  .toList(),
            )
          else
            Text(
              'لا توجد تخصصات مسجلة حالياً',
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColors.textSecondaryColor,
                fontFamily: 'Cairo',
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSpecialtyCard(String name) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryColor.withValues(alpha: 0.08),
            AppColors.greenLight.withValues(alpha: 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: AppColors.primaryColor.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.auto_stories_rounded,
            color: AppColors.primaryColor,
            size: 16.sp,
          ),
          SizedBox(width: 10.w),
          Text(
            name,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimaryColor,
              fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCertificationsSection() {
    return Container(
      padding: EdgeInsets.all(24.w),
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
                  color: const Color(0xFF10B981).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.verified_rounded,
                  color: const Color(0xFF10B981),
                  size: 18.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                'الشهادات والإجازات',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimaryColor,
                  fontFamily: 'Cairo',
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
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
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: AppColors.primaryColor.withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(
              Icons.emoji_events_rounded,
              color: AppColors.primaryColor,
              size: 20.sp,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimaryColor,
                    fontFamily: 'Cairo',
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  issuer,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.textSecondaryColor,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w600,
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
      padding: EdgeInsets.all(24.w),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(
                      Icons.rate_review_rounded,
                      color: const Color(0xFF6366F1),
                      size: 18.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    'آراء الطلاب',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimaryColor,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primaryColor,
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  'عرض الكل',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          if (widget.teacher.reviewsDetails != null &&
              widget.teacher.reviewsDetails!.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: widget.teacher.reviewsDetails!
                    .map((review) => _buildReviewItem(
                          review.studentName ?? 'طالب',
                          review.rating?.toDouble() ?? 0.0,
                          review.comment ?? '',
                          review.date ?? '',
                        ))
                    .toList(),
              ),
            )
          else
            Padding(
              padding: EdgeInsets.symmetric(vertical: 20.h),
              child: Center(
                child: Text(
                  'لا توجد تقييمات حالياً',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.textSecondaryColor,
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildReviewItem(
    String name,
    double rating,
    String comment,
    String time,
  ) {
    return Container(
      width: 300.w,
      margin: EdgeInsets.only(left: 16.w, top: 4.h, bottom: 12.h, right: 4.w),
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            child: Opacity(
              opacity: 0.05,
              child: Icon(
                Icons.format_quote_rounded,
                size: 40.sp,
                color: AppColors.primaryColor,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44.w,
                    height: 44.w,
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : '؟',
                        style: TextStyle(
                          color: AppColors.primaryColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 18.sp,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimaryColor,
                            fontFamily: 'Cairo',
                            height: 1.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4.h),
                        Row(
                          children: [
                            ...List.generate(
                              5,
                              (index) => Icon(
                                Icons.star_rounded,
                                color: index < rating.floor()
                                    ? Colors.amber
                                    : Colors.grey[300],
                                size: 14.sp,
                              ),
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              rating.toStringAsFixed(1),
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: AppColors.textSecondaryColor,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Cairo',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 18.h),
              Text(
                comment,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColors.textPrimaryColor.withValues(alpha: 0.8),
                  height: 1.6,
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w500,
                  fontStyle: FontStyle.italic,
                ),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 16.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(
                    Icons.access_time_rounded,
                    size: 12.sp,
                    color: AppColors.textSecondaryColor.withValues(alpha: 0.6),
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    time,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColors.textSecondaryColor.withValues(alpha: 0.6),
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBookingsTab() {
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
          // Section below calendar reacts to state
          BlocBuilder<BookingCubit, BookingState>(
            builder: (context, state) {
              // Loading state
              if (state is TeacherSlotsLoading) {
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: 40.h),
                  child: Center(
                    child: CircularProgressIndicator(
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
                      strokeWidth: 2,
                    ),
                  ),
                );
              }

              // No day selected yet
              if (_selectedDay == null) {
                return _buildSelectDayHint();
              }

              // Day selected — show slots or empty state
              final normalizedDay = DateTime(
                _selectedDay!.year,
                _selectedDay!.month,
                _selectedDay!.day,
              );
              final slots = _availableSlots[normalizedDay] ?? [];

              if (slots.isEmpty) {
                return _buildNoSlotsState();
              }

              return _buildTimeSlots();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSelectDayHint() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 32.h),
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
          Icon(
            Icons.touch_app_rounded,
            size: 48.sp,
            color: AppColors.primaryColor.withValues(alpha: 0.5),
          ),
          SizedBox(height: 12.h),
          Text(
            'اختر يوماً لعرض المواعيد',
            style: TextStyle(
              color: AppColors.textSecondaryColor,
              fontSize: 14.sp,
              fontFamily: 'Cairo',
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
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
          Icon(
            Icons.event_busy_rounded,
            size: 52.sp,
            color: Colors.grey[300],
          ),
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
        // Previous Month Button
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
                    Expanded(child: _buildMonthsList()),
                    Container(width: 1, color: Colors.grey[200]),
                    // Years List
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
    final monthNames = [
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
              _focusedDay = DateTime(year, _focusedDay.month, 1);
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
    final slots = allSlots;

    return Container(
      padding: EdgeInsets.all(24.w),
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
              const Spacer(),
              if (context.watch<BookingCubit>().state is TeacherSlotsLoading)
                SizedBox(
                  width: 16.w,
                  height: 16.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primaryColor,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 20.h),
          if (slots.isEmpty &&
              context.read<BookingCubit>().state is! TeacherSlotsLoading)
            SizedBox(
              width: double.infinity,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 32.h),
                child: Column(
                  children: [
                    Icon(
                      Icons.event_busy_rounded,
                      color: Colors.grey[300],
                      size: 48.sp,
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      'لا توجد مواعيد متاحة في هذا اليوم',
                      style: TextStyle(
                        color: AppColors.textSecondaryColor,
                        fontSize: 14.sp,
                        fontFamily: 'Cairo',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.4,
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
    bool isBooked = slot.isBooked;
    final fullTimeRange = 'من ${_formatTime(slot.startTime)} إلى ${_formatTime(slot.endTime)}';
    return InkWell(
      onTap: isBooked ? null : () => _showBookingConfirmation(slot),
      borderRadius: BorderRadius.circular(24.r),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: isBooked ? Colors.grey[50] : Colors.white,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(
            color: isBooked
                ? Colors.grey[200]!
                : AppColors.primaryColor.withValues(alpha: 0.1),
            width: 1.5,
          ),
          boxShadow: isBooked
              ? null
              : [
                  BoxShadow(
                    color: AppColors.primaryColor.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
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
                    height: 1.2,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                gradient: isBooked
                    ? null
                    : LinearGradient(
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

  void _showBookingConfirmation(TimeSlot slot) {
    final bookingCubit = context.read<BookingCubit>();
    final fullTimeRange = 'من ${_formatTime(slot.startTime)} إلى ${_formatTime(slot.endTime)}';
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
                        fullTimeRange,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline_rounded, color: Colors.amber[800], size: 20.sp),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          'تنبيه: يمكنك إلغاء الحجز حتى 90 دقيقة قبل البدء. بعد ذلك سيتم خصم الدقائق من رصيدك.',
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: Colors.amber[900],
                            fontFamily: 'Cairo',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          elevation: 0,
                        ),
                        child: BlocBuilder<BookingCubit, BookingState>(
                          builder: (context, state) {
                            if (state is BookSlotLoading) {
                              return const CircularProgressIndicator(
                                color: Colors.white,
                              );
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28.r),
        ),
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
                width: 80.w,
                height: 80.w,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 45.sp,
                  ),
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
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox.expand(
      child: Container(color: const Color(0xFFF8FAFC), child: child),
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}

class HeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height - 40.h);
    path.quadraticBezierTo(
      size.width / 2,
      size.height,
      size.width,
      size.height - 40.h,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
