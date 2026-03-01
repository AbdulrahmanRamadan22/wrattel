import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import 'track_item_card.dart';

class EducationalTracksList extends StatelessWidget {
  const EducationalTracksList({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 8.0.h),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            TrackItemCard(
              title: 'تأسيس القراءة والكتابة',
              icon: Icons.menu_book_rounded,
              bg: AppColors.lightMint,
              iconColor: AppColors.primaryColor,
            ),
            SizedBox(width: 12.w),

            TrackItemCard(
              title: 'الإقراء والإجازة',
              icon: Icons.library_books_rounded,
              bg: const Color(0xFFF3E5F5),
              iconColor: const Color(0xFF7B1FA2),
            ),
            SizedBox(width: 12.w),

            TrackItemCard(
              title: 'التحفيظ والتلقين',
              icon: Icons.psychology_alt_rounded,
              bg: AppColors.lightBlue,
              iconColor: Colors.blue,
            ),
            SizedBox(width: 12.w),

            TrackItemCard(
              title: 'التجويد وتصحيح التلاوة',
              icon: Icons.auto_awesome_rounded,
              bg: const Color(0xFFE0F2F1),
              iconColor: const Color(0xFF10B981),
            ),
            SizedBox(width: 12.w),

            TrackItemCard(
              title: 'المراجعة والتثبيت',
              icon: Icons.replay_rounded,
              bg: AppColors.lightPink,
              iconColor: Colors.red,
            ),
          ],
        ),
      ),
    );
  }
}
