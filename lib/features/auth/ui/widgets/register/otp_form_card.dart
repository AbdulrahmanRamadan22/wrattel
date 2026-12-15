import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/auth/ui/widgets/step_indicator.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/otp/app_otp_pinput.dart';
import '../../../../../core/widgets/otp/otp_email_sent_card.dart';
import '../../../../../core/widgets/otp/otp_resend_section.dart';
import '../../../../../core/widgets/otp/otp_timer_controller.dart';
import '../../../logic/auth_cubit.dart';
import '../../../logic/auth_state.dart';

class OtpFormCard extends StatelessWidget {
  const OtpFormCard({
    super.key,
    required this.email,
    required this.pinController,
    required this.timerController,
    required this.isComplete,
    required this.onVerify,
    required this.onChanged,
    required this.onResend,
  });

  final String email;
  final TextEditingController pinController;
  final OtpTimerController timerController;
  final bool isComplete;
  final VoidCallback onVerify;
  final ValueChanged<String> onChanged;
  final VoidCallback onResend;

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Step indicator ─────────────────────────────────────────
              const StepIndicator(currentStep: 2, totalSteps: 3),
              SizedBox(height: 20.h),

              // ── Email card ─────────────────────────────────────────────
              OtpEmailSentCard(email: email),
              SizedBox(height: 40.h),

              // ── OTP input ──────────────────────────────────────────────
              AppOtpPinput(
                controller: pinController,
                onChanged: onChanged,
              ),
              SizedBox(height: 40.h),

              // ── Verify button ──────────────────────────────────────────
              BlocBuilder<AuthCubit, AuthState>(
                buildWhen: (_, current) =>
                    current is VerifyOtpLoading ||
                    current is VerifyOtpSuccess ||
                    current is VerifyOtpFailure,
                builder: (context, state) => AppButton(
                  buttonText: 'تحقق',
                  onPressed: isComplete ? onVerify : null,
                  isLoading: state is VerifyOtpLoading,
                ),
              ),
              SizedBox(height: 24.h),

              // ── Resend section ─────────────────────────────────────────
              BlocBuilder<AuthCubit, AuthState>(
                buildWhen: (_, current) =>
                    current is SendOtpLoading ||
                    current is SendOtpSuccess ||
                    current is SendOtpCooldownActive ||
                    current is SendOtpFailure,
                builder: (context, state) => ListenableBuilder(
                  listenable: timerController,
                  builder: (_, __) => OtpResendSection(
                    secondsLeft: timerController.secondsLeft,
                    onResend: (state is SendOtpLoading ||
                            timerController.secondsLeft > 0)
                        ? null
                        : onResend,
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