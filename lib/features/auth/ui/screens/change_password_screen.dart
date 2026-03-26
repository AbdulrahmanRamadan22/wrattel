import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/helpers/extensions.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/core/widgets/app_button.dart';
import 'package:wrattel/core/widgets/show_error_dialog.dart';
import 'package:wrattel/core/widgets/show_loading_dialog.dart';
import 'package:wrattel/features/auth/data/models/change_password_request.dart';
import 'package:wrattel/features/auth/logic/auth_cubit.dart';
import 'package:wrattel/features/auth/logic/auth_state.dart';
import 'package:wrattel/features/auth/ui/widgets/auth_hero.dart';
import 'package:wrattel/features/auth/ui/widgets/password_field.dart';
import 'package:wrattel/features/auth/ui/widgets/password_strength_indicator.dart';

import '../../../../core/helpers/app_validators.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isCurrentPasswordVisible = false;
  bool _isNewPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  String _newPasswordValue = '';

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onChangePressed() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().changePassword(
          ChangePasswordRequest(
            currentPassword: _currentPasswordController.text.trim(),
            newPassword: _newPasswordController.text.trim(),
            newPasswordConfirmation: _confirmPasswordController.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.primaryColor,
        body: BlocListener<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is ChangePasswordLoading) {
              showLoadingDialog(context);
            } else if (state is ChangePasswordSuccess) {
              context.pop(); // dismiss loading
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppColors.primaryColor,
                  behavior: SnackBarBehavior.floating,
                ),
              );
              context.pop(); // go back to settings
            } else if (state is ChangePasswordFailure) {
              context.pop(); // dismiss loading
              setupErrorState(context, state.error);
            }
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthHero(
                greeting: 'تأمين الحساب',
                title: 'تغيير كلمة المرور',
                subtitle: 'يرجى إدخال كلمة المرور الحالية والجديدة لتحديث بياناتك',
              ),
              Expanded(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.backgroundColor,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(30.r)),
                  ),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 36.h),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          PasswordField(
                            controller: _currentPasswordController,
                            isPasswordVisible: _isCurrentPasswordVisible,
                            onTogglePassword: () => setState(() =>
                                _isCurrentPasswordVisible = !_isCurrentPasswordVisible),
                            onChanged: (_) {},
                            labelText: 'كلمة المرور الحالية',
                            hintText: 'أدخل كلمة المرور الحالية',
                            validator: (v) => v == null || v.isEmpty ? 'كلمة المرور الحالية مطلوبة' : null,
                          ),
                          SizedBox(height: 16.h),
                          PasswordField(
                            controller: _newPasswordController,
                            isPasswordVisible: _isNewPasswordVisible,
                            onTogglePassword: () => setState(
                                () => _isNewPasswordVisible = !_isNewPasswordVisible),
                            onChanged: (v) => setState(() => _newPasswordValue = v ?? ''),
                            labelText: 'كلمة المرور الجديدة',
                            hintText: 'أدخل كلمة المرور الجديدة',
                            validator: AppValidators.password,
                          ),
                          PasswordStrengthIndicator(password: _newPasswordValue),
                          SizedBox(height: 16.h),
                          PasswordField(
                            controller: _confirmPasswordController,
                            isPasswordVisible: _isConfirmPasswordVisible,
                            onTogglePassword: () => setState(() =>
                                _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
                            onChanged: (_) {},
                            labelText: 'تأكيد كلمة المرور الجديدة',
                            hintText: 'أعد إدخال كلمة المرور الجديدة',
                            validator: AppValidators.confirmPassword(_newPasswordValue),
                          ),
                          SizedBox(height: 32.h),
                          AppButton(
                            buttonText: 'تحديث كلمة المرور',
                            onPressed: _onChangePressed,
                          ),
                          SizedBox(height: 24.h),
                          TextButton(
                            onPressed: () => context.pop(),
                            child: Text(
                              'إلغاء التغيير',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
