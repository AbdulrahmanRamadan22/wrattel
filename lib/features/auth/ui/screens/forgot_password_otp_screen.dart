import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/helpers/extensions.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/core/widgets/show_error_dialog.dart';
import 'package:wrattel/core/widgets/show_loading_dialog.dart';
import 'package:wrattel/features/auth/logic/auth_cubit.dart';
import 'package:wrattel/features/auth/logic/auth_state.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/otp/otp_timer_controller.dart';
import '../widgets/auth_hero.dart';
import '../widgets/otp_form_card.dart';

class ForgotPasswordOtpScreen extends StatefulWidget {
  const ForgotPasswordOtpScreen({super.key, required this.email});


  final String email;

  @override
  State<ForgotPasswordOtpScreen> createState() =>
      _ForgotPasswordOtpScreenState();
}

class _ForgotPasswordOtpScreenState extends State<ForgotPasswordOtpScreen> {
  final _pinController = TextEditingController();
  late final _timerController = OtpTimerController();

  bool _isComplete = false;

  @override
  void dispose() {
    _pinController.dispose();
    _timerController.dispose();
    super.dispose();
  }

  void _onVerifyPressed() {
    if (!_isComplete) return;
    context.read<AuthCubit>().checkForgotPasswordOtp(
          email: widget.email,
          otp: _pinController.text.trim(),
        );
  }

  void _onResend() {
    _pinController.clear();
    setState(() => _isComplete = false);
    _timerController.restart();
    context.read<AuthCubit>().forgotPassword(widget.email);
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
              greeting: 'تحقق من بريدك',
              title: 'رمز التحقق',
              subtitle: 'أدخل الرمز المكوّن من 4 أرقام',
            ),
            OtpFormCard(
              email: widget.email,
              pinController: _pinController,
              timerController: _timerController,
              isComplete: _isComplete,
              onVerify: _onVerifyPressed,
              onChanged: (pin) => setState(() => _isComplete = pin.length == 4),
              onResend: _onResend,
            ),

            // ── BlocListener ────────────────────────────────────────────────
            _ForgotPasswordOtpBlocListener(email: widget.email),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// _ForgotPasswordOtpBlocListener
// ════════════════════════════════════════════════════════════════════════════

class _ForgotPasswordOtpBlocListener extends StatelessWidget {
  const _ForgotPasswordOtpBlocListener({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        // ── Check Forgot Password OTP ──────────────────────────────────
        if (state is CheckForgotPasswordOtpLoading) {
          showLoadingDialog(context);
        } else if (state is CheckForgotPasswordOtpSuccess) {
          context.pop(); // dismiss loading
          context.pushNamed(RoutesName.resetPasswordScreen, arguments: email);
        } else if (state is CheckForgotPasswordOtpFailure) {
          context.pop(); // dismiss loading
          setupErrorState(context, state.error);

          // ── Resend OTP (forgotPassword) ─────────────────────────────
        } else if (state is ForgotPasswordLoading) {
          showLoadingDialog(context);
        } else if (state is ForgotPasswordSuccess) {
          context.pop(); // dismiss loading
        } else if (state is ForgotPasswordFailure) {
          context.pop(); // dismiss loading
          setupErrorState(context, state.error);
        }
      },
      child: const SizedBox.shrink(),
    );
  }
}
