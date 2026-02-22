import 'package:flutter/material.dart';
import 'package:wrattel/core/theme/app_colors.dart';

import '../theme/app_text_styles.dart';

class PageTitle extends StatelessWidget {
  const PageTitle({super.key, this.title});

  final String? title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title ?? '',
      style: AppTextStyles.titleMedium.copyWith(
        color: AppColors.primaryColor,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
