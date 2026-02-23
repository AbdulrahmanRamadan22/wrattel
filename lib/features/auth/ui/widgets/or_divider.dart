import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.borderColor)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Text('أو', style: AppTextStyles.caption),
        ),
        const Expanded(child: Divider(color: AppColors.borderColor)),
      ],
    );
  }
}
