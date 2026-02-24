import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class StepIndicator extends StatelessWidget {
  const StepIndicator({super.key, 
    required this.currentStep,
    required this.totalSteps,
  });

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(totalSteps, (index) {
            final isActive = index < currentStep;
            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                height: 4.h,
                margin:
                    EdgeInsets.only(left: index < totalSteps - 1 ? 6.w : 0),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primaryColor
                      : AppColors.borderColor,
                  borderRadius: BorderRadius.circular(100.r),
                ),
              ),
            );
          }),
        ),
        SizedBox(height: 10.h),
        Text('الخطوة $currentStep من $totalSteps',
            style: AppTextStyles.caption),
      ],
    );
  }
}