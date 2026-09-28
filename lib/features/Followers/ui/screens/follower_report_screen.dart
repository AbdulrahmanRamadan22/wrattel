import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../data/models/followers_response.dart';

class FollowerReportScreen extends StatelessWidget {
  final FollowerModel follower;

  const FollowerReportScreen({super.key, required this.follower});

  String get _avatarChar =>
      follower.name?.isNotEmpty == true ? follower.name![0] : 'ت';

  /// Returns age from the API field, or calculates it from birth_date as fallback
  int? get _age {
    if (follower.age != null) return follower.age;
    if (follower.birthDate == null || follower.birthDate!.isEmpty) return null;
    try {
      final birth = DateTime.parse(follower.birthDate!);
      final today = DateTime.now();
      int age = today.year - birth.year;
      if (today.month < birth.month ||
          (today.month == birth.month && today.day < birth.day)) {
        age--;
      }
      return age;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = (follower.progressPercentage ?? 0).toDouble() / 100;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── SliverAppBar with gradient header ──────────────────────
          SliverAppBar(
            expandedHeight: 200.h,
            floating: false,
            pinned: true,
            backgroundColor: AppColors.primaryColor,
            title: Text(
              'تقرير الأداء',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primaryColorDark,
                      AppColors.primaryColor,
                      AppColors.greenLight,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20.w, 50.h, 20.w, 20.h),
                    child: Row(
                      children: [
                        Container(
                          width: 64.w,
                          height: 64.w,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.25),
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: Colors.white.withOpacity(0.5), width: 2),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _avatarChar,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 26.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                follower.name ?? 'بدون اسم',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                follower.email ?? '',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 13.sp,
                                ),
                              ),
                              if (_age != null) ...
                                [
                                  SizedBox(height: 6.h),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 10.w, vertical: 3.h),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      borderRadius:
                                          BorderRadius.circular(20.r),
                                      border: Border.all(
                                          color: Colors.white.withOpacity(0.4)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.cake_rounded,
                                          color: Colors.white,
                                          size: 12.sp,
                                        ),
                                        SizedBox(width: 4.w),
                                        Text(
                                          '$_age سنة',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 32.h),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Progress card ─────────────────────────────────────
                _SectionTitle(title: 'مستوى الإنجاز'),
                SizedBox(height: 10.h),
                AppCard(
                  padding:
                      EdgeInsets.all(AppDimensions.paddingM.w),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('نسبة التقدم الكلي',
                              style: AppTextStyles.labelLarge),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 12.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Text(
                              '${(progress * 100).toInt()}%',
                              style: AppTextStyles.labelLarge.copyWith(
                                color: AppColors.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      LinearProgressIndicator(
                        value: progress,
                        backgroundColor: AppColors.borderColor,
                        color: AppColors.primaryColor,
                        borderRadius: BorderRadius.circular(10.r),
                        minHeight: 10.h,
                      ),
                      SizedBox(height: 16.h),
                      Row(
                        children: [
                          Expanded(
                            child: _StatBox(
                              value:
                                  '${follower.sessionsThisMonth ?? 0}',
                              label: 'جلسات الشهر',
                              icon: Icons.calendar_today_rounded,
                              color: Colors.blue,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: _StatBox(
                              value:
                                  '${follower.dependentAvailableMinutes ?? 0}',
                              label: 'دقيقة متاحة',
                              icon: Icons.timer_rounded,
                              color: AppColors.accentColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20.h),

                // ── Next session ──────────────────────────────────────
                _SectionTitle(title: 'الجلسة القادمة'),
                SizedBox(height: 10.h),
                AppCard(
                  padding: EdgeInsets.all(AppDimensions.paddingM.w),
                  child: follower.nextSession != null &&
                          follower.nextSession!.isNotEmpty
                      ? Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(12.w),
                              decoration: BoxDecoration(
                                color: AppColors.lightMint,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.event_rounded,
                                color: AppColors.primaryColor,
                                size: 24.sp,
                              ),
                            ),
                            SizedBox(width: 14.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'موعد الجلسة',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.textSecondaryColor,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    follower.nextSession!,
                                    style: AppTextStyles.titleSmall.copyWith(
                                      color: AppColors.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : _EmptyState(
                          icon: Icons.event_busy_rounded,
                          message: 'لا توجد جلسات مجدولة حالياً',
                        ),
                ),

                SizedBox(height: 20.h),

                // ── Educational info ──────────────────────────────────
                _SectionTitle(title: 'المعلومات التعليمية'),
                SizedBox(height: 10.h),
                AppCard(
                  padding: EdgeInsets.all(AppDimensions.paddingM.w),
                  child: Column(
                    children: [
                      _InfoRow(
                        icon: Icons.menu_book_rounded,
                        label: 'المسار التعليمي',
                        value: follower.track ?? 'غير محدد',
                        iconColor: Colors.purple,
                      ),
                      _Divider(),
                      _InfoRow(
                        icon: Icons.bar_chart_rounded,
                        label: 'مستوى القراءة',
                        value: follower.readingLevel ?? 'غير محدد',
                        iconColor: Colors.blue,
                      ),
                      _Divider(),
                      _InfoRow(
                        icon: Icons.record_voice_over_rounded,
                        label: 'نوع القراءة',
                        value: follower.readingType ?? 'غير محدد',
                        iconColor: Colors.teal,
                      ),
                      _Divider(),
                      _InfoRow(
                        icon: Icons.auto_stories_rounded,
                        label: 'كمية المحفوظات',
                        value: follower.memorizedAmount ?? 'غير محدد',
                        iconColor: AppColors.primaryColor,
                      ),
                      _Divider(),
                      _InfoRow(
                        icon: Icons.card_membership_rounded,
                        label: 'الباقة الحالية',
                        value: follower.planName ?? 'لا توجد باقة',
                        iconColor: AppColors.accentColor,
                      ),
                    ],
                  ),
                ),

              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Helper Widgets ───────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4.w,
          height: 18.h,
          decoration: BoxDecoration(
            color: AppColors.primaryColor,
            borderRadius: BorderRadius.circular(4.r),
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          title,
          style: AppTextStyles.titleSmall.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const _StatBox({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 14.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20.sp),
          SizedBox(height: 8.h),
          Text(
            value,
            style: AppTextStyles.titleSmall.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 20.sp,
            ),
          ),
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondaryColor,
              fontSize: 11.sp,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Row(
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 16.sp),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondaryColor,
                    fontSize: 11.sp,
                  ),
                ),
                Text(
                  value,
                  style: AppTextStyles.labelLarge.copyWith(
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
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      color: AppColors.borderColor,
      height: 1,
      thickness: 1,
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Center(
        child: Column(
          children: [
            Icon(icon, color: AppColors.textSecondaryColor, size: 36.sp),
            SizedBox(height: 8.h),
            Text(
              message,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
