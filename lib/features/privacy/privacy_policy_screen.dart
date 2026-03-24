import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const _sections = [
    _PolicyData('1. أنواع البيانات', 'بيانات حساب، بيانات جلسات، تسجيلات، بيانات تقنية، وبيانات دفع (عبر مزودي الدفع).', Icons.data_usage_rounded),
    _PolicyData('2. الأساس القانوني (GDPR)', 'تنفيذ عقد، موافقة صريحة، مصالح مشروعة، وامتثال قانوني.', Icons.fact_check_rounded),
    _PolicyData('3. جدول الاحتفاظ بالبيانات', 'تسجيلات الجلسات: 90 يومًا.\nسجلات الدفع: 5 سنوات.\nالحسابات غير النشطة: حذف بعد 24 شهرًا.\nبيانات الدعم الفني: 24 شهرًا.', Icons.history_rounded),
    _PolicyData('4. نقل البيانات دوليًا', 'يتم نقل البيانات باستخدام Standard Contractual Clauses (SCC) وتدابير حماية تقنية وتنظيمية.', Icons.sync_alt_rounded),
    _PolicyData('5. أمن البيانات', 'تشفير SSL/TLS، تخزين مقيد، صلاحيات محدودة، ومراجعات أمنية دورية.', Icons.security_rounded),
    _PolicyData('6. الإخطار بخرق أمني', 'في حال خرق يؤثر على البيانات: يتم إخطار الجهات المختصة خلال 72 ساعة إذا تطلب القانون. يتم إخطار المستخدمين عند اللزوم.', Icons.notifications_active_rounded),
    _PolicyData('7. حقوق المستخدم (GDPR)', 'الوصول، التصحيح، الحذف، التقييد، نقل البيانات، وسحب الموافقة.', Icons.accessibility_new_rounded),
    _PolicyData('8. COPPA (خصوصية الأطفال)', 'إذا تم جمع بيانات من طفل دون السن القانوني في الولايات المتحدة: يتم الحصول على موافقة ولي الأمر، ويمكن لولي الأمر طلب حذف البيانات.', Icons.child_care_rounded),
    _PolicyData('9. ملحق معالجة البيانات (DPA)', 'يعالج مزودو الخدمة البيانات فقط نيابة عن ورتِّل، ويخضعون لاتفاقيات حماية بيانات وتدابير أمنية مكافئة.', Icons.business_center_rounded),
    _PolicyData('10. تعديل السياسة', 'يجوز تعديل هذه السياسة. استمرار الاستخدام يعد موافقة.', Icons.edit_note_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'سياسة الخصوصية',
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
        padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(18.w),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: AppColors.primaryColor.withValues(alpha: 0.1),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.privacy_tip_rounded,
                      color: AppColors.primaryColor, size: 24.sp),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Text(
                      'نحن نهتم بخصوصيتك وحماية بياناتك وفق المعايير العالمية.',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: AppColors.textPrimaryColor,
                        fontWeight: FontWeight.w500,
                        height: 1.6,
                        fontFamily: 'Cairo',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 32.h),
            ..._sections.map((s) => _PolicySection(
                  title: s.title,
                  content: s.content,
                  icon: s.icon,
                )),
            SizedBox(height: 16.h),
            Center(
              child: Text(
                'ورتل • Waratel App © 2026',
                style: TextStyle(
                  color: AppColors.textSecondaryColor.withValues(alpha: 0.5),
                  fontSize: 12.sp,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
  }
}

class _PolicyData {
  const _PolicyData(this.title, this.content, this.icon);
  final String title, content;
  final IconData icon;
}

class _PolicySection extends StatelessWidget {
  const _PolicySection({
    required this.title,
    required this.content,
    required this.icon,
  });

  final String title, content;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 32.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(icon, color: Colors.white, size: 20.sp),
              ),
              SizedBox(width: 14.w),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryColor,
                    fontFamily: 'Cairo',
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: Text(
              content,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.textPrimaryColor.withValues(alpha: 0.8),
                height: 1.7,
                fontFamily: 'Cairo',
              ),
            ),
          ),
          SizedBox(height: 24.h),
          Divider(color: AppColors.borderColor.withValues(alpha: 0.5)),
        ],
      ),
    );
  }
}
