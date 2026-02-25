import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/helpers/extensions.dart';

import '../../../../core/routing/routes_name.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/otp/otp_timer_controller.dart';
import '../../../../core/widgets/show_error_dialog.dart';
import '../../../../core/widgets/show_loading_dialog.dart';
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
  late final _timerController = OtpTimerController();

  bool _isComplete = false;

  @override
  void initState() {
    super.initState();
    final existingPin = context.read<AuthCubit>().otp ?? '';
    _pinController = TextEditingController(text: existingPin);
    _isComplete = existingPin.length == 4;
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
    _pinController.clear();
    setState(() => _isComplete = false);
    _timerController.restart();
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
            _RegisterOtpBlocListener(email: widget.email),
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
  const _RegisterOtpBlocListener({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        // ── Verify OTP ─────────────────────────────────────────────────
        if (state is VerifyOtpLoading) {
          showLoadingDialog(context);
        } else if (state is VerifyOtpSuccess) {
          context.pop(); // dismiss loading
          context.pushNamed(RoutesName.completeProfileScreen, arguments: email);
        } else if (state is VerifyOtpFailure) {
          context.pop(); // dismiss loading
          setupErrorState(context, state.error);

          // ── Resend OTP ─────────────────────────────────────────────────
        } else if (state is SendOtpLoading) {
          showLoadingDialog(context);
        } else if (state is SendOtpSuccess) {
          context.pop(); // dismiss loading
        } else if (state is SendOtpFailure) {
          context.pop(); // dismiss loading
          setupErrorState(context, state.error);
          (context, state.error.getErrorMessage());
        }
      },
      child: const SizedBox.shrink(),
    );
  }
}
