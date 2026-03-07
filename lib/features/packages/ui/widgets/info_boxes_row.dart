import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/packages/ui/widgets/info_box.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/package_plan.dart';

/// Minutes and validity days shown side by side.
class InfoBoxesRow extends StatelessWidget {
  const InfoBoxesRow({super.key, required this.package});

  final PackagePlan package;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InfoBox(
            icon: Icons.access_time_rounded,
            value: '${package.baseMinutes}',
            label: 'دقيقة',
            color: AppColors.primaryColor,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: InfoBox(
            icon: Icons.calendar_today_rounded,
            value: '${package.validityDays}',
            label: 'يوم',
            color: AppColors.primaryColor,
          ),
        ),
      ],
    );
  }
}
