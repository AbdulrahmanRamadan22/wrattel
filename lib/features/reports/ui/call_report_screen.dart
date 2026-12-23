import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/features/reports/data/models/call_report_response.dart';
import 'package:wrattel/features/reports/logic/report_cubit.dart';
import 'package:wrattel/features/reports/logic/report_state.dart';

enum ReportType { call, booking }

class CallReportScreen extends StatefulWidget {
  final int id;
  final ReportType type;
  final bool autoFallback;
  final String? teacherName;
  final String? teacherPhoto;
  final String? sessionDate;

  const CallReportScreen({
    super.key,
    required this.id,
    this.type = ReportType.booking,
    this.autoFallback = false,
    this.teacherName,
    this.teacherPhoto,
    this.sessionDate,
  });

  @override
  State<CallReportScreen> createState() => _CallReportScreenState();
}

class _CallReportScreenState extends State<CallReportScreen> {
  @override
  void initState() {
    super.initState();
    _fetchReport();
  }

  void _fetchReport() {
    if (widget.autoFallback) {
      context.read<ReportCubit>().getReportWithFallback(
            widget.id,
            preferredType: widget.type,
          );
    } else if (widget.type == ReportType.call) {
      context.read<ReportCubit>().getCallReport(widget.id);
    } else {
      context.read<ReportCubit>().getBookingReport(widget.id);
    }
  }

  ReportType _effectiveType([ReportState? state]) {
    if (state is ReportSuccess) {
      final rt = state.report.reportableType?.toLowerCase() ?? '';
      if (rt.contains('call')) return ReportType.call;
      if (rt.contains('booking') || rt.contains('slot')) {
        return ReportType.booking;
      }
    }
    return widget.type;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: BlocBuilder<ReportCubit, ReportState>(
        builder: (context, state) {
          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              _buildSliverHeader(state),
              if (state is ReportLoading)
                const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryColor,
                    ),
                  ),
                )
              else if (state is ReportFailure)
                SliverFillRemaining(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: 64.sp,
                            color: Colors.red[300],
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            state.error.getErrorMessage(),
                            style: TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 14.sp,
                              color: Colors.grey[600],
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 20.h),
                          ElevatedButton.icon(
                            onPressed: _fetchReport,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text(
                              'إعادة المحاولة',
                              style: TextStyle(fontFamily: 'Cairo'),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else if (state is ReportSuccess)
                _buildReportContent(state.report)
              else
                const SliverFillRemaining(child: SizedBox.shrink()),
            ],
          );
        },
      ),
    );
  }

  SliverAppBar _buildSliverHeader(ReportState state) {
    final teacherName =
        (state is ReportSuccess ? state.report.teacherName : null) ??
            widget.teacherName ??
            'المعلم';
    final teacherPhoto =
        (state is ReportSuccess ? state.report.teacherPhoto : null) ??
            widget.teacherPhoto;
    final sessionDate =
        (state is ReportSuccess ? state.report.createdAt ?? state.report.sessionDate : null) ??
            widget.sessionDate;

    final title = _effectiveType(state) == ReportType.call
        ? 'تقرير المكالمة'
        : 'تقرير الحجز';

    return SliverAppBar(
      expandedHeight: 210.h,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.primaryColor,
      centerTitle: true,
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontFamily: 'Cairo',
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: _buildHeaderContent(teacherName, teacherPhoto, sessionDate),
      ),
    );
  }

  Widget _buildHeaderContent(
    String teacherName,
    String? teacherPhoto,
    String? sessionDate,
  ) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryColorDark,
            AppColors.primaryColor,
            Color(0xFF26B99A),
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 55.h, 20.w, 16.h),
          child: Row(
            children: [
              Container(
                width: 66.w,
                height: 66.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.6),
                    width: 2.5,
                  ),
                  color: Colors.white.withValues(alpha: 0.2),
                ),
                child: ClipOval(
                  child: teacherPhoto != null && teacherPhoto.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: teacherPhoto,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => const Icon(
                            Icons.person_rounded,
                            color: Colors.white,
                          ),
                          errorWidget: (_, __, ___) => const Icon(
                            Icons.person_rounded,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.person_rounded,
                          color: Colors.white,
                          size: 36,
                        ),
                ),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      teacherName,
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: 'Cairo',
                        fontSize: 17.sp,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4.h),
                    if (sessionDate != null && sessionDate.isNotEmpty)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20.r),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              color: Colors.white,
                              size: 11.sp,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              sessionDate,
                              style: TextStyle(
                                color: Colors.white,
                                fontFamily: 'Cairo',
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    SizedBox(height: 6.h),
                    const _HeaderBadge(
                      icon: Icons.verified_rounded,
                      label: 'تقرير معتمد من المعلم',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  SliverList _buildReportContent(CallReportData report) {
    // 1. Reception level & Attendance data
    final hasStatusCards =
        report.attendanceStatus != null || report.receptionLevel != null;

    // 2. Numerical grades if present
    final grades = <_GradeItem>[
      _GradeItem(
        icon: Icons.record_voice_over_rounded,
        label: 'التلاوة',
        grade: report.recitationGradeDouble,
        color: const Color(0xFF3B82F6),
      ),
      _GradeItem(
        icon: Icons.auto_fix_high_rounded,
        label: 'التجويد',
        grade: report.tajweedGradeDouble,
        color: const Color(0xFF8B5CF6),
      ),
      _GradeItem(
        icon: Icons.memory_rounded,
        label: 'الحفظ',
        grade: report.memorizationGradeDouble,
        color: const Color(0xFF059669),
      ),
      _GradeItem(
        icon: Icons.psychology_rounded,
        label: 'الفهم والاستيعاب',
        grade: report.understandingGradeDouble,
        color: const Color(0xFFF59E0B),
      ),
      _GradeItem(
        icon: Icons.sentiment_satisfied_alt_rounded,
        label: 'السلوك والأدب',
        grade: report.behaviorGradeDouble,
        color: const Color(0xFFEC4899),
      ),
      _GradeItem(
        icon: Icons.how_to_reg_rounded,
        label: 'الحضور والانتظام',
        grade: report.attendanceGradeDouble,
        color: const Color(0xFF0EA5E9),
      ),
    ];
    final validGrades = grades.where((g) => g.grade != null).toList();

    final notesText = report.effectiveNotes;
    final sessionContentText = report.effectiveSessionContent;

    return SliverList(
      delegate: SliverChildListDelegate([
        SizedBox(height: 20.h),

        // ── Overall Grade Card (if available) ──────────────────────────
        if (report.overallGradeDouble != null) ...[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: _OverallGradeCard(grade: report.overallGradeDouble!),
          ),
          SizedBox(height: 16.h),
        ],

        // ── Status & Level Cards (Attendance & Reception Level) ────────
        if (hasStatusCards) ...[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                if (report.attendanceStatus != null)
                  Expanded(
                    child: _StatusCard(
                      icon: Icons.person_pin_circle_rounded,
                      title: 'حالة الحضور',
                      value: _formatAttendance(report.attendanceStatus!),
                      color: _getAttendanceColor(report.attendanceStatus!),
                      bgColor: _getAttendanceColor(report.attendanceStatus!)
                          .withValues(alpha: 0.08),
                    ),
                  ),
                if (report.attendanceStatus != null &&
                    report.receptionLevel != null)
                  SizedBox(width: 12.w),
                if (report.receptionLevel != null)
                  Expanded(
                    child: _StatusCard(
                      icon: Icons.signal_cellular_alt_rounded,
                      title: 'مستوى الاستيعاب',
                      value: _formatReceptionLevel(report.receptionLevel!),
                      color: _getReceptionColor(report.receptionLevel!),
                      bgColor: _getReceptionColor(report.receptionLevel!)
                          .withValues(alpha: 0.08),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: 20.h),
        ],

        // ── Detailed Grades (if available) ──────────────────────────────
        if (validGrades.isNotEmpty) ...[
          const _SectionTitle(
            icon: Icons.bar_chart_rounded,
            title: 'تقييمات الجلسة',
            subtitle: 'تقييم المعلم لكل محور',
          ),
          SizedBox(height: 12.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: validGrades
                  .map((g) => Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: _GradeRow(item: g),
                      ))
                  .toList(),
            ),
          ),
          SizedBox(height: 12.h),
        ],

        // ── Session Content / Recitation Text ───────────────────────────
        if (sessionContentText != null &&
            sessionContentText.trim().isNotEmpty) ...[
          const _SectionTitle(
            icon: Icons.auto_stories_rounded,
            title: 'محتوى الجلسة',
            subtitle: 'ما تم إنجازه ودراسته خلال الجلسة',
          ),
          SizedBox(height: 12.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: _InfoCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      Icons.book_rounded,
                      color: AppColors.primaryColor,
                      size: 20.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      sessionContentText,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14.sp,
                        color: AppColors.textPrimaryColor,
                        height: 1.6,
                        fontWeight: FontWeight.w500,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 20.h),
        ],

        // ── Teacher Notes ──────────────────────────────────────────────
        if (notesText != null && notesText.trim().isNotEmpty) ...[
          const _SectionTitle(
            icon: Icons.sticky_note_2_rounded,
            title: 'ملاحظات المعلم',
            subtitle: 'توجيهات وإرشادات المعلم للطالب',
          ),
          SizedBox(height: 12.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: _InfoCard(
              color: const Color(0xFFFFFBEB),
              borderColor: const Color(0xFFFDE68A),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      Icons.lightbulb_rounded,
                      color: const Color(0xFFF59E0B),
                      size: 20.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      notesText,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14.sp,
                        color: const Color(0xFF78350F),
                        height: 1.6,
                        fontWeight: FontWeight.w500,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 20.h),
        ],

        // ── Next Lesson Plan ───────────────────────────────────────────
        if (report.nextLessonPlan != null &&
            report.nextLessonPlan!.trim().isNotEmpty) ...[
          const _SectionTitle(
            icon: Icons.arrow_circle_right_rounded,
            title: 'خطة الدرس القادم',
            subtitle: 'ما سيتم التركيز عليه في الجلسة التالية',
          ),
          SizedBox(height: 12.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: _InfoCard(
              color: const Color(0xFFF0FDF4),
              borderColor: const Color(0xFFBBF7D0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFF059669).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      Icons.flag_rounded,
                      color: const Color(0xFF059669),
                      size: 20.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      report.nextLessonPlan!,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 14.sp,
                        color: const Color(0xFF064E3B),
                        height: 1.6,
                        fontWeight: FontWeight.w500,
                      ),
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 20.h),
        ],

        // ── Completed Surahs ───────────────────────────────────────────
        if (report.completedSurahs != null &&
            report.completedSurahs!.isNotEmpty) ...[
          const _SectionTitle(
            icon: Icons.menu_book_rounded,
            title: 'السور المكتملة',
            subtitle: 'ما تم إنجازه في هذه الجلسة',
          ),
          SizedBox(height: 12.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: report.completedSurahs!
                  .map(
                    (s) => Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: AppColors.primaryColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        s,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          SizedBox(height: 20.h),
        ],

        // ── Session Meta Info Card ─────────────────────────────────────
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _MetaItem(
                  icon: Icons.numbers_rounded,
                  label: 'رقم التقرير',
                  value: '#${report.id ?? widget.id}',
                ),
                Container(
                  height: 30.h,
                  width: 1,
                  color: const Color(0xFFE2E8F0),
                ),
                _MetaItem(
                  icon: (report.reportableType?.toLowerCase().contains('call') ??
                          widget.type == ReportType.call)
                      ? Icons.video_call_rounded
                      : Icons.calendar_month_rounded,
                  label: (report.reportableType?.toLowerCase().contains('call') ??
                          widget.type == ReportType.call)
                      ? 'رقم المكالمة'
                      : 'رقم الحجز',
                  value: '#${report.reportableId ?? widget.id}',
                ),
                if (report.createdAt != null) ...[
                  Container(
                    height: 30.h,
                    width: 1,
                    color: const Color(0xFFE2E8F0),
                  ),
                  _MetaItem(
                    icon: Icons.access_time_rounded,
                    label: 'وقت التسجيل',
                    value: report.createdAt!.split(' ').first,
                  ),
                ],
              ],
            ),
          ),
        ),

        SizedBox(height: 40.h),
      ]),
    );
  }

  static String _formatAttendance(String status) {
    switch (status.toLowerCase()) {
      case 'present':
        return 'حاضر';
      case 'absent':
        return 'غائب';
      case 'late':
        return 'متأخر';
      default:
        return status;
    }
  }

  static Color _getAttendanceColor(String status) {
    switch (status.toLowerCase()) {
      case 'present':
        return const Color(0xFF10B981);
      case 'absent':
        return const Color(0xFFEF4444);
      case 'late':
        return const Color(0xFFF59E0B);
      default:
        return AppColors.primaryColor;
    }
  }

  static String _formatReceptionLevel(String level) {
    switch (level.toLowerCase()) {
      case 'excellent':
        return 'ممتاز ⭐⭐⭐';
      case 'very_good':
      case 'very good':
        return 'جيد جداً ⭐⭐';
      case 'good':
        return 'جيد ⭐';
      case 'acceptable':
        return 'مقبول';
      case 'needs_improvement':
        return 'يحتاج تحسين';
      default:
        return level;
    }
  }

  static Color _getReceptionColor(String level) {
    switch (level.toLowerCase()) {
      case 'excellent':
        return const Color(0xFF10B981);
      case 'very_good':
      case 'very good':
        return const Color(0xFF0EA5E9);
      case 'good':
        return const Color(0xFFF59E0B);
      default:
        return const Color(0xFF8B5CF6);
    }
  }
}

// ── Supporting Widgets ────────────────────────────────────────────────────────

class _HeaderBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  const _HeaderBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 12.sp),
          SizedBox(width: 4.w),
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontFamily: 'Cairo',
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;
  final Color bgColor;

  const _StatusCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.05),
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
              Container(
                padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(icon, color: color, size: 16.sp),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11.sp,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetaItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13.sp, color: Colors.grey[500]),
            SizedBox(width: 4.w),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11.sp,
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 13.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimaryColor,
          ),
        ),
      ],
    );
  }
}

class _OverallGradeCard extends StatelessWidget {
  final double grade;
  const _OverallGradeCard({required this.grade});

  String get _gradeLabel {
    if (grade >= 90) return 'ممتاز 🌟';
    if (grade >= 80) return 'جيد جداً 👏';
    if (grade >= 70) return 'جيد 👍';
    if (grade >= 60) return 'مقبول';
    return 'يحتاج تحسين';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F766E), Color(0xFF0D9488)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0D9488).withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'التقييم الكلي',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13.sp,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  _gradeLabel,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 10.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10.r),
                  child: LinearProgressIndicator(
                    value: grade / 100,
                    backgroundColor: Colors.white.withValues(alpha: 0.3),
                    color: Colors.white,
                    minHeight: 8.h,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 20.w),
          Container(
            width: 72.w,
            height: 72.w,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.4),
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                '${grade.toInt()}%',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GradeItem {
  final IconData icon;
  final String label;
  final double? grade;
  final Color color;
  const _GradeItem({
    required this.icon,
    required this.label,
    required this.grade,
    required this.color,
  });
}

class _GradeRow extends StatelessWidget {
  final _GradeItem item;
  const _GradeRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final grade = item.grade ?? 0;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: item.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(item.icon, color: item.color, size: 18.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item.label,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimaryColor,
                      ),
                    ),
                    Text(
                      '${grade.toInt()}%',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13.sp,
                        fontWeight: FontWeight.bold,
                        color: item.color,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10.r),
                  child: LinearProgressIndicator(
                    value: grade / 100,
                    backgroundColor: item.color.withValues(alpha: 0.1),
                    color: item.color,
                    minHeight: 6.h,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _SectionTitle({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(icon, color: AppColors.primaryColor, size: 18.sp),
          ),
          SizedBox(width: 10.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryColor,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 11.sp,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final Color? borderColor;

  const _InfoCard({required this.child, this.color, this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: borderColor ?? const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}
