import 'package:flutter/material.dart';

import '../theme/app_text_styles.dart';

class UserInfo extends StatelessWidget {
  const UserInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'مرحباً بك،',
          style: AppTextStyles.labelSmall.copyWith(height: 1.2),
        ),
        Text(
          'أحمد محمد',
          style: AppTextStyles.labelLarge.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}
