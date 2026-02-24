import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/helpers/extensions.dart';
import 'package:wrattel/features/auth/ui/widgets/register/password_section.dart';
import 'package:wrattel/features/auth/ui/widgets/step_indicator.dart';

import '../../../../core/routing/routes_name.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../widgets/app_bottom_row.dart';

class ResetPasswordFormCard extends StatelessWidget {
  const ResetPasswordFormCard({super.key, 
    required this.formKey,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.isPasswordVisible,
    required this.isConfirmPasswordVisible,
    required this.isLoading,
    required this.passwordValue,
    required this.onTogglePassword,
    required this.onToggleConfirmPassword,
    required this.onPasswordChanged,
    required this.onReset,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final bool isPasswordVisible;
  final bool isConfirmPasswordVisible;
  final bool isLoading;
  final String passwordValue;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirmPassword;
  final ValueChanged<String?> onPasswordChanged;
  final VoidCallback onReset;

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
                const StepIndicator(currentStep: 3, totalSteps: 3),
                SizedBox(height: 20.h),
                // ── Password Section ───────────────────────────────────────
                PasswordSection(
                  passwordController: passwordController,
                  confirmPasswordController: confirmPasswordController,
                  isPasswordVisible: isPasswordVisible,
                  isConfirmPasswordVisible: isConfirmPasswordVisible,
                  passwordValue: passwordValue,
                  onTogglePassword: onTogglePassword,
                  onToggleConfirmPassword: onToggleConfirmPassword,
                  onPasswordChanged: onPasswordChanged,
                ),
                SizedBox(height: 32.h),

                // ── Submit ─────────────────────────────────────────────────
                AppButton(
                  buttonText: 'تغيير كلمة المرور',
                  onPressed: onReset,
                  isLoading: isLoading,
                ),
                SizedBox(height: 24.h),

                // ── Back to login ──────────────────────────────────────────
                AuthBottomRow(
                  question: 'تذكرت كلمة المرور؟',
                  actionText: 'تسجيل الدخول',
                  onTap: () => context.pushReplacementNamed(
                    RoutesName.loginScreen,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}