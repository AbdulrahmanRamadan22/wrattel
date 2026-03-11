import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/helpers/extensions.dart';
import 'package:wrattel/core/theme/app_colors.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F7F5),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 220.h,
            pinned: true,
            elevation: 0,
            backgroundColor: AppColors.primaryColor,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
              onPressed: () => context.pop(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primaryColor,
                      const Color(0xFF0A8F6E),
                      AppColors.primaryColor.withValues(alpha: 0.8),
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      top: -20.h, right: -30.w,
                      child: Container(
                        width: 180.w, height: 180.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.06),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -10.h, left: -30.w,
                      child: Container(
                        width: 130.w, height: 130.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.05),
                        ),
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(height: 36.h),
                          Container(
                            padding: EdgeInsets.all(14.w),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.auto_stories_rounded, color: Colors.white, size: 38.sp),
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            'رتّـل',
                            style: TextStyle(
                              fontSize: 26.sp, fontWeight: FontWeight.w900,
                              color: Colors.white, fontFamily: 'Cairo',
                              letterSpacing: 1,
                            ),
                          ),
                          Text(
                            'الإصدار 1.0.0',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.white.withValues(alpha: 0.8),
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 40.h),
              child: Column(
                children: [
                  // Mission Card
                  _buildCard(
                    icon: Icons.mosque_rounded,
                    iconBg: const Color(0xFFE0F2F1),
                    iconColor: AppColors.primaryColor,
                    title: 'رسالتنا',
                    body: 'رتّل منصة تعليمية إسلامية متخصصة في تعليم القرآن الكريم وعلوم التجويد، تجمع الطالب بنخبة من المعلمين المتخصصين عبر الإنترنت بأسلوب تفاعلي ومرن.',
                  ),
                  SizedBox(height: 16.h),
                  _buildCard(
                    icon: Icons.star_rounded,
                    iconBg: const Color(0xFFFFF8E1),
                    iconColor: Colors.orange[700]!,
                    title: 'لماذا رتّل؟',
                    body: 'نؤمن أن تعلّم القرآن حق للجميع، لذلك توفّر رتّل تجربة تعليمية سهلة وآمنة ومتاحة من أي مكان في العالم، بجلسات مباشرة ومسجّلة وحلقات جماعية.',
                  ),
                  SizedBox(height: 24.h),
                  // Features
                  _buildSectionTitle('مميزات التطبيق'),
                  SizedBox(height: 12.h),
                  _buildFeaturesGrid(),
                  SizedBox(height: 24.h),
                  // Footer
                  Text(
                    '© 2026 رتّل. جميع الحقوق محفوظة.',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey[500],
                      fontFamily: 'Cairo',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String body,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20, offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12.r)),
            child: Icon(icon, color: iconColor, size: 22.sp),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.sp, fontWeight: FontWeight.bold,
                    color: const Color(0xFF1E293B), fontFamily: 'Cairo',
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  body,
                  style: TextStyle(
                    fontSize: 12.sp, color: Colors.grey[600],
                    fontFamily: 'Cairo', height: 1.7,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesGrid() {
    final features = [
      (Icons.videocam_rounded, 'حلقات مباشرة', const Color(0xFFE3F2FD), Colors.blue[700]!),
      (Icons.history_edu_rounded, 'تسجيلات الدروس', const Color(0xFFE8F5E9), Colors.green[700]!),
      (Icons.group_rounded, 'حلقات جماعية', const Color(0xFFE0F2F1), AppColors.primaryColor),
      (Icons.school_rounded, 'معلمون معتمدون', const Color(0xFFFFF8E1), Colors.orange[700]!),
      (Icons.notifications_rounded, 'إشعارات فورية', const Color(0xFFEDE7F6), Colors.purple[600]!),
      (Icons.star_half_rounded, 'تقييم المعلمين', const Color(0xFFFFEBEE), Colors.red[400]!),
    ];

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12.w,
      mainAxisSpacing: 12.h,
      children: features.map((f) => _buildFeatureItem(f.$1, f.$2, f.$3, f.$4)).toList(),
    );
  }

  Widget _buildFeatureItem(IconData icon, String label, Color bg, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10, offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20.sp),
          ),
          SizedBox(height: 8.h),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10.sp, fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B), fontFamily: 'Cairo',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerRight,
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16.sp, fontWeight: FontWeight.w900,
          color: const Color(0xFF1E293B), fontFamily: 'Cairo',
        ),
      ),
    );
  }
}
