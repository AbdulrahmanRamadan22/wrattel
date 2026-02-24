import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/auth/ui/widgets/step_indicator.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/otp/app_otp_pinput.dart';
import '../../../../../core/widgets/otp/otp_email_sent_card.dart';
import '../../../../../core/widgets/otp/otp_resend_section.dart';
import '../../../../../core/widgets/otp/otp_timer_controller.dart';

class OtpFormCard extends StatelessWidget {
  const OtpFormCard({
    super.key,
    required this.email,
    required this.pinController,
    required this.timerController,
    required this.isLoading,
    required this.isComplete,
    required this.onVerify,
    required this.onChanged,
  });

  final String email;
  final TextEditingController pinController;
  final OtpTimerController timerController;
  final bool isLoading;
  final bool isComplete;
  final VoidCallback onVerify;
  final ValueChanged<String> onChanged;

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
              OtpEmailSentCard(email: email),
              SizedBox(height: 40.h),
              AppOtpPinput(controller: pinController, onChanged: onChanged),
              SizedBox(height: 40.h),
              AppButton(
                buttonText: 'تحقق',
                onPressed: isComplete ? onVerify : null,
                isLoading: isLoading,
              ),
              SizedBox(height: 24.h),

              // ── ListenableBuilder عشان الـ timer يـ rebuild لوحده بس ──
              ListenableBuilder(
                listenable: timerController,
                builder: (_, __) => OtpResendSection(
                  secondsLeft: timerController.secondsLeft,
                  onResend: timerController.restart,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
