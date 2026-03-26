import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/helpers/extensions.dart';
import 'package:wrattel/features/auth/ui/widgets/app_bottom_row.dart';
import 'package:flutter/gestures.dart';
import 'package:wrattel/features/auth/ui/widgets/info_note.dart';

import '../../../../../core/helpers/app_validators.dart';
import '../../../../../core/routing/routes_name.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/app_text_form_field.dart';
import '../step_indicator.dart';

class RegisterEmailFormCard extends StatefulWidget {
  const RegisterEmailFormCard({
    super.key,
    required this.formKey,
    required this.emailController,
    required this.onContinue,
    this.isLoading = false,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final VoidCallback onContinue;
  final bool isLoading;

  @override
  State<RegisterEmailFormCard> createState() => _RegisterEmailFormCardState();
}

class _RegisterEmailFormCardState extends State<RegisterEmailFormCard> {
  bool _isAgreed = false;

  void _onContinuePressed() {
    if (!_isAgreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'يرجى الموافقة على الشروط والأحكام للمتابعة',
            style: TextStyle(fontFamily: 'Cairo'),
          ),
          backgroundColor: AppColors.errorColor,
        ),
      );
      return;
    }
    widget.onContinue();
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24.w, 36.h, 24.w, 24.h),
          child: Form(
            key: widget.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Step indicator ─────────────────────────────────────────
                const StepIndicator(currentStep: 1, totalSteps: 3),
                SizedBox(height: 20.h),

                // ── Email ──────────────────────────────────────────────────
                AppTextFormField(
                  controller: widget.emailController,
                  hintText: 'أدخل بريدك الإلكتروني',
                  labelText: 'البريد الإلكتروني',
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  prefixIcon: const Icon(Icons.email_outlined),
                  validator: AppValidators.email,
                ),
                SizedBox(height: 12.h),

                // ── Info note ──────────────────────────────────────────────
                InfoNote(
                  text: 'سنرسل رمز تحقق مكوّن من 4 أرقام إلى بريدك الإلكتروني',
                ),
                SizedBox(height: 12.h),
                // ── Terms & Privacy Agreement ─────────────────────────────
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 24.w,
                      height: 24.h,
                      child: Checkbox(
                        value: _isAgreed,
                        onChanged: (value) => setState(() => _isAgreed = value ?? false),
                        activeColor: AppColors.primaryColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.r)),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppColors.textSecondaryColor,
                            fontFamily: 'Cairo',
                            height: 1.5,
                          ),
                          children: [
                            const TextSpan(text: 'أوافق على '),
                            TextSpan(
                              text: 'شروط الاستخدام',
                              style: const TextStyle(
                                color: AppColors.primaryColor,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () => context.pushNamed(RoutesName.termsScreen),
                            ),
                            const TextSpan(text: ' و '),
                            TextSpan(
                              text: 'سياسة الخصوصية',
                              style: const TextStyle(
                                color: AppColors.primaryColor,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () => context.pushNamed(RoutesName.privacyPolicyScreen),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24.h),

                AppButton(
                  buttonText: 'متابعة',
                  onPressed: _onContinuePressed,
                  isLoading: widget.isLoading,
                ),
                SizedBox(height: 24.h),

                // ── Login row ──────────────────────────────────────────────
                AuthBottomRow(
                  question: 'لديك حساب بالفعل؟',
                  actionText: 'تسجيل الدخول',
                  onTap: () =>
                      context.pushReplacementNamed(RoutesName.loginScreen),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
