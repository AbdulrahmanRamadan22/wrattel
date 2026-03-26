import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';

class InfoColumn extends StatelessWidget {
  const InfoColumn({super.key, 
    required this.name,
    required this.specialty,
    required this.nationality,
    required this.statusText,
    required this.statusColor,
  });

  final String name;
  final String specialty;
  final String nationality;
  final String statusText;
  final Color statusColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimaryColor,
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          specialty,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 10.sp, color: AppColors.textSecondaryColor),
        ),
        SizedBox(height: 1.h),
        Row(
          children: [
            Text(
              nationality,
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondaryColor,
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(horizontal: 6.w),
              width: 3.w,
              height: 3.w,
              decoration: const BoxDecoration(color: Colors.grey, shape: BoxShape.circle),
            ),
            Text(
              statusText,
              style: TextStyle(
                fontSize: 9.sp,
                fontWeight: FontWeight.w600,
                color: statusColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
