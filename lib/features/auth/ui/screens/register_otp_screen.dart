import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/helpers/extensions.dart';

import '../../../../core/routing/routes_name.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/otp/otp_timer_controller.dart';
import '../../../../core/widgets/show_error_dialog.dart';
import '../../logic/auth_cubit.dart';
import '../../logic/auth_state.dart';
import '../widgets/auth_hero.dart';
import '../widgets/register/otp_form_card.dart';

class RegisterOtpScreen extends StatefulWidget {
  const RegisterOtpScreen({super.key, required this.email});

  final String email;

  @override
  State<RegisterOtpScreen> createState() => _RegisterOtpScreenState();
}

class _RegisterOtpScreenState extends State<RegisterOtpScreen> {
  late final TextEditingController _pinController;
  late final OtpTimerController _timerController;

  bool _isComplete = false;

  @override
  void initState() {
    super.initState();
    final authCubit = context.read<AuthCubit>();
    final existingPin = authCubit.otp ?? '';
    _pinController = TextEditingController(text: existingPin);
    _isComplete = existingPin.length == 4;

    final remainingCooldown =
        authCubit.getRemainingOtpCooldownSeconds(widget.email);
    _timerController = OtpTimerController(
      seconds: AuthCubit.otpResendCooldownSeconds,
      initialSeconds: remainingCooldown,
    );
  }

  @override
  void dispose() {
    _pinController.dispose();
    _timerController.dispose();
    super.dispose();
  }

  void _onVerifyPressed() {
    if (!_isComplete) return;
    context.read<AuthCubit>().verifyOtp(
      email: widget.email,
      otp: _pinController.text.trim(),
    );
  }

  void _onResend() {
    if (_timerController.secondsLeft > 0) return;
    _pinController.clear();
    setState(() => _isComplete = false);
    context.read<AuthCubit>().sendOtp(widget.email);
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

            // ── BlocListener ───────────────────────────────────────────────
            _RegisterOtpBlocListener(
              email: widget.email,
              timerController: _timerController,
            ),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// _RegisterOtpBlocListener
// ════════════════════════════════════════════════════════════════════════════

class _RegisterOtpBlocListener extends StatelessWidget {
  const _RegisterOtpBlocListener({
    required this.email,
    required this.timerController,
  });

  final String email;
  final OtpTimerController timerController;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent != true) return;

        // ── Verify OTP ─────────────────────────────────────────────────
        if (state is VerifyOtpSuccess) {
          context.pushNamed(RoutesName.completeProfileScreen, arguments: email);
        } else if (state is VerifyOtpFailure) {
          setupErrorState(context, state.error);

          // ── Resend OTP ─────────────────────────────────────────────────
        } else if (state is SendOtpSuccess) {
          timerController.restart(
            customSeconds: AuthCubit.otpResendCooldownSeconds,
          );
        } else if (state is SendOtpCooldownActive) {
          timerController.setRemainingSeconds(state.remainingSeconds);
        } else if (state is SendOtpFailure) {
          if (state.remainingSeconds != null || state.error.status == '429') {
            timerController.setRemainingSeconds(
              state.remainingSeconds ?? AuthCubit.otpResendCooldownSeconds,
            );
          }
          setupErrorState(context, state.error);
        }
      },
      child: const SizedBox.shrink(),
    );
  }
}
