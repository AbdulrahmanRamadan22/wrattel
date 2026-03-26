import 'package:flutter/material.dart';
import 'package:wrattel/core/helpers/extensions.dart';

import '../../../../core/routing/routes_name.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class ForgotPasswordButton extends StatelessWidget {
  const ForgotPasswordButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: TextButton(
        onPressed: () {
          context.pushNamed(RoutesName.forgotPasswordScreen);
        },
        child: Text(
          'نسيت كلمة المرور؟',
          style: AppTextStyles.buttonMedium.copyWith(
            color: AppColors.primaryColor,
          ),
        ),
      ),
    );
  }
}
