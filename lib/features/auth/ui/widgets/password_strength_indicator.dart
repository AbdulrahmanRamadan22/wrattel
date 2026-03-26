import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/helpers/app_regex.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class PasswordStrengthIndicator extends StatelessWidget {
  const PasswordStrengthIndicator({super.key, required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(top: 10.h, right: 4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Rule(label: '8 أحرف على الأقل', isValid: AppRegex.hasMinLength(password)),
          SizedBox(height: 6.h),
          _Rule(label: 'يحتوي على حرف', isValid: AppRegex.hasLetter(password)),
          SizedBox(height: 6.h),
          _Rule(label: 'يحتوي على رقم', isValid: AppRegex.hasNumber(password)),
        ],
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule({required this.label, required this.isValid});

  final String label;
  final bool isValid;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          width: 18.w,
          height: 18.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isValid ? AppColors.successColor : AppColors.borderColor,
          ),
          child: Icon(
            isValid ? Icons.check_rounded : Icons.close_rounded,
            size: 11.sp,
            color: Colors.white,
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: isValid ? AppColors.successColor : AppColors.textSecondaryColor,
          ),
        ),
      ],
    );
  }
}