import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/routing/routes_name.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/cache/shared_pref.dart';
import '../../../core/cache/shared_pref_keys.dart';

class TermsAgreementScreen extends StatefulWidget {
  const TermsAgreementScreen({super.key});

  @override
  State<TermsAgreementScreen> createState() => _TermsAgreementScreenState();
}

class _TermsAgreementScreenState extends State<TermsAgreementScreen> {
  bool _isAgreed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 24.h),
              Center(
                child: Container(
                  padding: EdgeInsets.all(24.w),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primaryColor.withValues(alpha: 0.1),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.verified_user_rounded,
                    color: AppColors.primaryColor,
                    size: 50.sp,
                  ),
                ),
              ),
              SizedBox(height: 32.h),
              Text(
                'اتفاقية الاستخدام',
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryColor,
                  fontFamily: 'Cairo',
                ),
              ),
              SizedBox(height: 16.h),
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: AppColors.borderColor.withValues(alpha: 0.5)),
                  ),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'يرجى قراءة هذه الشروط والأحكام بعناية قبل استخدام خدمات ورتِّل.',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimaryColor,
                            fontFamily: 'Cairo',
                            height: 1.6,
                          ),
                        ),
                        SizedBox(height: 16.h),
                        _buildAgreementSection('1. طبيعة الخدمة', 'ورتِّل منصة تقنية تعليمية تُمكّن المستخدمين من تلقي تعليم القرآن الكريم عبر جلسات مباشرة صوتية أو مرئية.'),
                        _buildAgreementSection('2. الأهلية', 'يجب أن تكون مؤهلاً قانونياً في بلدك. القاصر يستخدم الخدمة بموافقة ولي الأمر.'),
                        _buildAgreementSection('3. الجلسات والتسجيل', 'قد يتم تسجيل الجلسات: صوت فقط أو صوت وصورة بحسب نوع الجلسة.'),
                        Text(
                          'والمزيد من البنود التفصيلية المذكورة في صفحة الشروط والأحكام الكاملة...',
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: AppColors.textSecondaryColor,
                            fontFamily: 'Cairo',
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 24.h),
              
              // Custom Checkbox Row
              InkWell(
                onTap: () {
                  setState(() {
                    _isAgreed = !_isAgreed;
                  });
                },
                borderRadius: BorderRadius.circular(12.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: Row(
                    children: [
                      Container(
                        width: 24.w,
                        height: 24.w,
                        decoration: BoxDecoration(
                          color: _isAgreed ? AppColors.primaryColor : Colors.transparent,
                          borderRadius: BorderRadius.circular(6.r),
                          border: Border.all(
                            color: _isAgreed ? AppColors.primaryColor : AppColors.textHintColor,
                            width: 2,
                          ),
                        ),
                        child: _isAgreed
                            ? Icon(Icons.check, color: Colors.white, size: 16.sp)
                            : null,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.pushNamed(context, RoutesName.termsScreen),
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'أوافق على ',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: AppColors.textPrimaryColor,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                                TextSpan(
                                  text: 'الشروط والأحكام و سياسة الخصوصية',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    color: AppColors.primaryColor,
                                    fontWeight: FontWeight.bold,
                                    decoration: TextDecoration.underline,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              SizedBox(height: 24.h),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isAgreed ? _handleAgreement : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    disabledBackgroundColor: Colors.grey[200],
                    padding: EdgeInsets.symmetric(vertical: 18.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25.r),
                    ),
                    elevation: _isAgreed ? 4 : 0,
                    shadowColor: AppColors.primaryColor.withValues(alpha: 0.3),
                  ),
                  child: Text(
                    'الموافقة والمتابعة',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: _isAgreed ? Colors.white : AppColors.textSecondaryColor,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ),
              ),
              SizedBox(height: 12.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAgreementSection(String title, String content) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryColor,
              fontFamily: 'Cairo',
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            content,
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.textPrimaryColor.withValues(alpha: 0.8),
              fontFamily: 'Cairo',
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  void _handleAgreement() async {
    await SharedPrefHelper.saveData(key: SharedPrefKeys.termsAgreement, value: true);
    if (mounted) {
      Navigator.pushReplacementNamed(context, RoutesName.loginScreen);
    }
  }
}
