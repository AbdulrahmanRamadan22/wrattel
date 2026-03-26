import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/helpers/extensions.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/core/widgets/show_error_dialog.dart';
import 'package:wrattel/core/widgets/show_loading_dialog.dart';
import 'package:wrattel/features/auth/data/models/reset_password_request.dart';
import 'package:wrattel/features/auth/logic/auth_cubit.dart';
import 'package:wrattel/features/auth/logic/auth_state.dart';
import 'package:wrattel/features/auth/ui/screens/reset_password_form_card.dart';

import '../../../../core/theme/app_colors.dart';
import '../widgets/auth_hero.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, required this.email});

  static const routeName = '/reset-password';

  final String email;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  String _passwordValue = '';

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onResetPressed() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().resetPassword(
          ResetPasswordRequest(
            email: widget.email,
            password: _passwordController.text.trim(),
            passwordConfirmation: _confirmPasswordController.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.primaryColor,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthHero(
              greeting: 'تقريباً انتهينا',
              title: 'كلمة مرور جديدة',
              subtitle: 'اختر كلمة مرور قوية لحسابك',
            ),
            ResetPasswordFormCard(
              formKey: _formKey,
              passwordController: _passwordController,
              confirmPasswordController: _confirmPasswordController,
              isPasswordVisible: _isPasswordVisible,
              isConfirmPasswordVisible: _isConfirmPasswordVisible,
              passwordValue: _passwordValue,
              onTogglePassword: () =>
                  setState(() => _isPasswordVisible = !_isPasswordVisible),
              onToggleConfirmPassword: () => setState(
                  () => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
              onPasswordChanged: (v) =>
                  setState(() => _passwordValue = v ?? ''),
              onReset: _onResetPressed,
            ),

            // ── BlocListener ────────────────────────────────────────────────
            const _ResetPasswordBlocListener(),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// _ResetPasswordBlocListener
// ════════════════════════════════════════════════════════════════════════════

class _ResetPasswordBlocListener extends StatelessWidget {
  const _ResetPasswordBlocListener();

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is ResetPasswordLoading) {
          showLoadingDialog(context);
        } else if (state is ResetPasswordSuccess) {
          context.pop(); // dismiss loading
          context.pushReplacementNamed(RoutesName.loginScreen);
        } else if (state is ResetPasswordFailure) {
          context.pop(); // dismiss loading
          setupErrorState(context, state.error);
        }
      },
      child: const SizedBox.shrink(),
    );
  }
}
