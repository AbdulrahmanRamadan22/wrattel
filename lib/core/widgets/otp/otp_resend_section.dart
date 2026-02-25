import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class OtpResendSection extends StatelessWidget {
  const OtpResendSection({
    super.key,
    required this.secondsLeft,
    required this.onResend,
    this.question = 'لم تستلم الرمز؟',
    this.resendText = 'إعادة الإرسال',
  });

  final int secondsLeft;
  final VoidCallback? onResend;
  final String question;
  final String resendText;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(question, style: AppTextStyles.bodySmall),
        SizedBox(height: 4.h),
        secondsLeft == 0
            ? TextButton(
                onPressed: onResend,
                child: Text(
                  resendText,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: onResend != null
                        ? AppColors.primaryColor
                        : AppColors.textSecondaryColor,
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.primaryColor,
                  ),
                ),
              )
            : Text(
                '$resendText بعد ${secondsLeft}s',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondaryColor,
                ),
              ),
      ],
    );
  }
}
