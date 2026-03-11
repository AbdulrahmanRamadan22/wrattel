
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const _features = [
    _FeatureData(
      'على مدار الساعة',
      'جلسات مباشرة بالصوت أو الفيديو متاحة لك في أي وقت، 24 ساعة يومياً.',
      Icons.access_time_filled_rounded,
    ),
    _FeatureData(
      'مختلف الأعمار',
      'مهما كان عمرك أو مستواك، ستجد معلماً متخصصاً ومنهجاً يناسبك.',
      Icons.groups_rounded,
    ),
    _FeatureData(
      'خطط مرنة',
      'اختر خطتك ومسارك التعليمي المفضل بلا قيود وبحسب وقت فراغك.',
      Icons.calendar_month_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Very light grey for background contrast
      appBar: AppBar(
        title: Text(
          'عن ورتل',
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
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // ── Hero Section ─────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 48.h),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40.r),
                  bottomRight: Radius.circular(40.r),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryColor.withValues(alpha: 0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.3),
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      color: Colors.white,
                      size: 40.sp,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  Text(
                    'لماذا نحن؟',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.accentColor,
                      letterSpacing: 1.2,
                      fontFamily: 'Cairo',
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'تجربة تعليمية فريدة',
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      fontFamily: 'Cairo',
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'نجمع بين الأصالة والتقنية الحديثة لتحقيق أهدافك.',
                    style: TextStyle(
                      fontSize: 15.sp,
                      color: Colors.white.withValues(alpha: 0.9),
                      height: 1.6,
                      fontFamily: 'Cairo',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            SizedBox(height: 32.h),

            // ── Features Title ───────────────────────────────────────────
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'ماذا نقدم لك؟',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimaryColor,
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
            ),
            
            SizedBox(height: 16.h),

            // ── Feature Cards ────────────────────────────────────────────
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              itemCount: _features.length,
              itemBuilder: (context, index) {
                final feature = _features[index];
                return _FeatureItem(
                  title: feature.title,
                  description: feature.description,
                  icon: feature.icon,
                );
              },
            ),

            SizedBox(height: 40.h),
            
            // ── Footer Logo/Motto ────────────────────────────────────────
            Opacity(
              opacity: 0.5,
              child: Column(
                children: [
                  Icon(Icons.eco_rounded, color: AppColors.primaryColor, size: 24.sp),
                  SizedBox(height: 8.h),
                  Text(
                    'ورتل • لتعلم القرآن الكريم',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: AppColors.textSecondaryColor,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ],
              ),
            ),
            
            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
  }
}

class _FeatureData {
  const _FeatureData(this.title, this.description, this.icon);
  final String title, description;
  final IconData icon;
}

class _FeatureItem extends StatelessWidget {
  const _FeatureItem({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title, description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: AppColors.borderColor.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(15.r),
            ),
            child: Icon(
              icon,
              color: AppColors.primaryColor,
              size: 26.sp,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimaryColor,
                    fontFamily: 'Cairo',
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.textSecondaryColor,
                    height: 1.5,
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
}