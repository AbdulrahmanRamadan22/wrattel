import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class RegisterRow extends StatelessWidget {
  const RegisterRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      // textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          'ليس لديك حساب؟',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondaryColor,
          ),
        ),
        TextButton(
          onPressed: () {}, // TODO: navigate to register
          child: Text(
            'إنشاء حساب',
            style: AppTextStyles.buttonMedium.copyWith(
              color: AppColors.primaryColor,
            ),
          ),
        ),
      ],
    );
  }
}
