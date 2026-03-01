import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/theme/app_dimensions.dart';
import 'package:wrattel/features/home/ui/widgets/stat_item.dart';

class StudentStats extends StatelessWidget {
  const StudentStats({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingM.w,
        vertical: AppDimensions.paddingS.h,
      ),
      child: Row(
        children: [
          Expanded(
            child: StatItem(
              label: 'ساعات التعلم',
              value: '12.5 ساعة',
              icon: Icons.access_time_filled_rounded,
              bg: Color(0xFFE0F2F1), // Light Teal
              color: Color(0xFF009688), // Teal
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: StatItem(
              label: 'محفظتي',
              value: '350 ريال',
              icon: Icons.account_balance_wallet_rounded,
              bg: Color(0xFFFFF8E1), // Light Amber
              color: Color(0xFFFFC107), // Amber
            ),
          ),
        ],
      ),
    );
  }
}
