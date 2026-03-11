import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  static const _sections = [
    _TermData('1. طبيعة الخدمة', 'ورتِّل منصة تقنية تعليمية تُمكّن المستخدمين من تلقي تعليم القرآن الكريم عبر جلسات مباشرة صوتية أو مرئية.\nالمعلمون مقدمو خدمة مستقلون.\nلا تضمن ورتِّل نتائج تعليمية محددة.', Icons.info_outline_rounded),
    _TermData('2. الأهلية', 'يجب أن تكون مؤهلاً قانونياً في بلدك.\nالقاصر يستخدم الخدمة بموافقة ولي الأمر.\nقد يُطلب إثبات موافقة ولي الأمر.', Icons.person_outline_rounded),
    _TermData('3. الجلسات والتسجيل', '3.1 التسجيل: قد يتم تسجيل الجلسات: صوت فقط أو صوت وصورة بحسب نوع الجلسة.\n3.2 المراقبة الصامتة: يحق للإدارة دخول الجلسة كمراقب صامت لأغراض: الجودة، حماية القُصّر، التحقيق، الامتثال. ويوافق المستخدم على ذلك صراحة.', Icons.video_call_outlined),
    _TermData('4. المدفوعات', 'تتم عبر مزودي دفع معتمدين.\nلا تخزن ورتِّل بيانات بطاقات.\nيخضع الاسترداد لسياسة المتجر أو بوابة الدفع.\nيحق تجميد الحساب في حالات الاشتباه الاحتيالي.', Icons.payments_outlined),
    _TermData('5. قواعد السلوك', 'يحظر: إساءة الاستخدام، مشاركة وسائل خارجية، محاولة التحايل، نشر محتوى غير قانوني، واختراق النظام.', Icons.gavel_rounded),
    _TermData('6. القوة القاهرة (Force Majeure)', 'لا تتحمل ورتِّل المسؤولية عن أي إخفاق ناتج عن ظروف خارجة عن السيطرة مثل: الكوارث الطبيعية، انقطاع الإنترنت العالمي، عقوبات دولية، اضطرابات سياسية، وأعطال مزودي الخدمات.', Icons.cloud_off_rounded),
    _TermData('7. الامتثال للتصدير والعقوبات', 'يقر المستخدم أنه: لا يخضع لعقوبات دولية، لا يستخدم الخدمة من مناطق محظورة، ولا ينتهك قوانين التصدير.', Icons.public_rounded),
    _TermData('8. الملكية الفكرية', 'جميع الحقوق محفوظة لورتِّل.', Icons.copyright_rounded),
    _TermData('9. حدود المسؤولية', 'إلى الحد الأقصى المسموح به قانونًا: لا تتحمل ورتِّل الأضرار غير المباشرة. الحد الأقصى للمسؤولية = إجمالي المدفوعات خلال آخر 3 أشهر أو 100 دولار أمريكي أيهما أكبر.', Icons.warning_amber_rounded),
    _TermData('10. التنازل عن الدعاوى الجماعية', 'يوافق المستخدم على أن أي نزاع يتم بشكل فردي، ولا يجوز رفع دعاوى جماعية أو تمثيلية.', Icons.group_off_rounded),
    _TermData('11. التحكيم الدولي', 'أي نزاع يُحال أولًا للحل الودي لمدة 30 يومًا، ثم إلى تحكيم دولي ملزم وفق قواعد ICC في دولة محايدة يحددها الكيان المشغِّل. اللغة: الإنجليزية. القرار نهائي وملزم.', Icons.balance_rounded),
    _TermData('12. أنواع البيانات', 'بيانات حساب، بيانات جلسات، تسجيلات، بيانات تقنية، وبيانات دفع (عبر مزودي الدفع).', Icons.data_usage_rounded),
    _TermData('13. الأساس القانوني (GDPR)', 'تنفيذ عقد، موافقة صريحة، مصالح مشروعة، وامتثال قانوني.', Icons.fact_check_rounded),
    _TermData('14. جدول الاحتفاظ بالبيانات', 'تسجيلات الجلسات: 90 يومًا.\nسجلات الدفع: 5 سنوات.\nالحسابات غير النشطة: حذف بعد 24 شهرًا.\nبيانات الدعم الفني: 24 شهرًا.', Icons.history_rounded),
    _TermData('15. نقل البيانات دوليًا', 'يتم نقل البيانات باستخدام Standard Contractual Clauses (SCC) وتدابير حماية تقنية وتنظيمية.', Icons.sync_alt_rounded),
    _TermData('16. أمن البيانات', 'تشفير SSL/TLS، تخزين مقيد، صلاحيات محدودة، ومراجعات أمنية دورية.', Icons.security_rounded),
    _TermData('17. الإخطار بخرق أمني', 'في حال خرق يؤثر على البيانات: يتم إخطار الجهات المختصة خلال 72 ساعة إذا تطلب القانون. يتم إخطار المستخدمين عند اللزوم.', Icons.notifications_active_rounded),
    _TermData('18. حقوق المستخدم (GDPR)', 'الوصول، التصحيح، الحذف، التقييد، نقل البيانات، وسحب الموافقة.', Icons.accessibility_new_rounded),
    _TermData('19. COPPA (خصوصية الأطفال)', 'إذا تم جمع بيانات من طفل دون السن القانوني في الولايات المتحدة: يتم الحصول على موافقة ولي الأمر، ويمكن لولي الأمر طلب حذف البيانات.', Icons.child_care_rounded),
    _TermData('20. ملحق معالجة البيانات (DPA)', 'يعالج مزودو الخدمة البيانات فقط نيابة عن ورتِّل، ويخضعون لاتفاقيات حماية بيانات وتدابير أمنية مكافئة.', Icons.business_center_rounded),
    _TermData('21. إجراءات حقوق الطبع والنشر (DMCA)', 'إذا كنت تعتقد أن محتوى ينتهك حقوقك، أرسل إخطارًا إلى info@wartil.com يتضمن وصف العمل، الرابط، بيانات التواصل، وإقرار حسن نية.', Icons.mark_as_unread_rounded),
    _TermData('22. تعديل السياسة', 'يجوز تعديل هذه السياسة. استمرار الاستخدام يعد موافقة.', Icons.edit_note_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'الشروط والأحكام و سياسة الخصوصية',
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
            // ── Intro Info Card ──────────────────────────────────────────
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
                  Icon(Icons.gavel_rounded,
                      color: AppColors.primaryColor, size: 24.sp),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Text(
                      'يرجى قراءة هذه الشروط والأحكام بعناية قبل استخدام خدمات ورتِّل.',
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

            // ── Policies ─────────────────────────────────────────────────
            ..._sections.map((s) => _TermSection(
                  title: s.title,
                  content: s.content,
                  icon: s.icon,
                )),

            SizedBox(height: 16.h),
            Center(
              child: Column(
                children: [
                  Icon(Icons.verified_user_rounded, color: AppColors.primaryColor.withValues(alpha: 0.3), size: 32.sp),
                  SizedBox(height: 12.h),
                  Text(
                    'ورتل • Waratel App © 2026',
                    style: TextStyle(
                      color: AppColors.textSecondaryColor.withValues(alpha: 0.5),
                      fontSize: 12.sp,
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

class _TermData {
  const _TermData(this.title, this.content, this.icon);
  final String title, content;
  final IconData icon;
}

class _TermSection extends StatelessWidget {
  const _TermSection({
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
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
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
          Divider(
            color: AppColors.borderColor.withValues(alpha: 0.5),
            thickness: 1,
            indent: 10.w,
            endIndent: 10.w,
          ),
        ],
      ),
    );
  }
}