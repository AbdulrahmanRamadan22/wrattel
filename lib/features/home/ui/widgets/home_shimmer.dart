import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/widgets/app_shimmer.dart';
import 'package:wrattel/features/home/ui/widgets/live_maqra_card.dart';
import 'package:wrattel/features/home/ui/widgets/next_session_card.dart';
import 'package:wrattel/features/home/ui/widgets/student_stats.dart';
import 'package:wrattel/features/home/data/models/available_sessions_response.dart';

import '../../../../core/theme/app_dimensions.dart';

class HomeShimmer extends StatelessWidget {
  const HomeShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingM.w,
          vertical: AppDimensions.paddingS.h,
        ),
        child: Column(
          children: [
            const StudentStats(),
            SizedBox(height: 12.h),
            const NextSessionCard(
              sheikhName: 'الشيخ منصور علي',
              sessionTime: '12:30 م',
            ),
            SizedBox(height: 24.h),
            LiveMaqraCard(
              session: SessionModel(
                title: 'مقرأة الفجر المباشرة',
                teacherName: 'الشيخ محمد علي',
                status: 'live',
                isJoinable: true,
              ),
            ),
            SizedBox(height: 24.h),
            // Add some placeholder headers and lists if needed, 
            // but these core cards cover the most visual space.
          ],
        ),
      ),
    );
  }
}
