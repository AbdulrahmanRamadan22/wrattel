import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/helpers/extensions.dart';

import '../../../../core/routing/routes_name.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import 'email_field.dart';
import 'forgot_password_button.dart';
import 'or_divider.dart';
import 'password_field.dart';
import 'password_strength_indicator.dart';
import 'app_bottom_row.dart';

class LoginFormCard extends StatefulWidget {
  const LoginFormCard({
    super.key,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.isPasswordVisible,
    required this.isLoading,
    required this.onTogglePassword,
    required this.onLogin,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool isPasswordVisible;
  final bool isLoading;
  final VoidCallback onTogglePassword;
  final VoidCallback onLogin;

  @override
  State<LoginFormCard> createState() => _LoginFormCardState();
}

class _LoginFormCardState extends State<LoginFormCard> {
  String _passwordValue = '';

  void _onPasswordChanged(String? value) =>
      setState(() => _passwordValue = value ?? '');

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.backgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16.w, 50.h, 16.w, 24.h),
          child: Form(
            key: widget.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EmailField(controller: widget.emailController),
                SizedBox(height: 24.h),
                PasswordField(
                  controller: widget.passwordController,
                  isPasswordVisible: widget.isPasswordVisible,
                  onTogglePassword: widget.onTogglePassword,
                  onChanged: _onPasswordChanged,
                ),
                PasswordStrengthIndicator(password: _passwordValue),
                SizedBox(height: 8.h),
                const ForgotPasswordButton(),
                SizedBox(height: 8.h),
                AppButton(
                  buttonText: 'تسجيل الدخول',
                  onPressed: widget.onLogin,
                  isLoading: widget.isLoading,
                ),
                SizedBox(height: 32.h),
                const OrDivider(),
                SizedBox(height: 20.h),
                AuthBottomRow(
                  question: 'ليس لديك حساب؟',
                  actionText: 'إنشاء حساب',
                  onTap: () => context.pushReplacementNamed(
                    RoutesName.registerEmailScreen,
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
