import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/helpers/extensions.dart';
import 'package:wrattel/features/auth/ui/widgets/app_bottom_row.dart';
import 'package:wrattel/features/auth/ui/widgets/info_note.dart';

import '../../../../../core/helpers/app_validators.dart';
import '../../../../../core/routing/routes_name.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/app_text_form_field.dart';
import '../step_indicator.dart';

class RegisterEmailFormCard extends StatelessWidget {
  const RegisterEmailFormCard({
    super.key,
    required this.formKey,
    required this.emailController,
    required this.isLoading,
    required this.onContinue,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final bool isLoading;
  final VoidCallback onContinue;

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
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Step indicator ─────────────────────────────────────────
                const StepIndicator(currentStep: 1, totalSteps: 3),
                SizedBox(height: 20.h),

                // ── Email ──────────────────────────────────────────────────
                AppTextFormField(
                  controller: emailController,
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
                SizedBox(height: 32.h),

                AppButton(
                  buttonText: 'متابعة',
                  onPressed: onContinue,
                  isLoading: isLoading,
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
