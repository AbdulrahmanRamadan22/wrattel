import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/auth/ui/widgets/password_field.dart';

import '../../../../../core/helpers/app_validators.dart';
import '../../../../../core/widgets/section_label.dart';
import '../../widgets/password_strength_indicator.dart';

class PasswordSection extends StatelessWidget {
  const PasswordSection({
    super.key,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.isPasswordVisible,
    required this.isConfirmPasswordVisible,
    required this.passwordValue,
    required this.onTogglePassword,
    required this.onToggleConfirmPassword,
    required this.onPasswordChanged,
  });

  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final bool isPasswordVisible;
  final bool isConfirmPasswordVisible;
  final String passwordValue;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirmPassword;
  final ValueChanged<String?> onPasswordChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionLabel(label: 'كلمة المرور'),
        SizedBox(height: 14.h),

        // ── Password ───────────────────────────────────────────────────────
        PasswordField(
          controller: passwordController,
          isPasswordVisible: isPasswordVisible,
          onTogglePassword: onTogglePassword,
          onChanged: onPasswordChanged,
        ),
        PasswordStrengthIndicator(password: passwordValue),
        SizedBox(height: 14.h),

        // ── Confirm Password ───────────────────────────────────────────────
        PasswordField(
          controller: confirmPasswordController,
          isPasswordVisible: isConfirmPasswordVisible,
          onTogglePassword: onToggleConfirmPassword,
          onChanged: (_) {},
          
          hintText: 'أعد إدخال كلمة المرور',
          labelText: 'تأكيد كلمة المرور',
          validator: (value) =>
              AppValidators.confirmPassword(passwordController.text)(value),
        ),
      ],
    );
  }
}