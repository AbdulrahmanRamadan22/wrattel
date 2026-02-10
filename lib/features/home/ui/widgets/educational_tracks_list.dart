import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import 'track_item_card.dart';

class EducationalTracksList extends StatelessWidget {
  const EducationalTracksList({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          TrackItemCard(
            title: 'تأسيس القراءة',
            icon: Icons.menu_book_rounded,
            bg: AppColors.lightMint,
            iconColor: AppColors.primaryColor,
          ),
          SizedBox(width: 12.w),
          TrackItemCard(
            title: 'مسار التحفيظ',
            icon: Icons.psychology_alt_rounded,
            bg: AppColors.lightBlue,
            iconColor: Colors.blue,
          ),
          SizedBox(width: 12.w),
          TrackItemCard(
            title: 'تصحيح التلاوة',
            icon: Icons.check_circle_outline_rounded,
            bg: AppColors.lightYellow,
            iconColor: Colors.orange,
          ),
          SizedBox(width: 12.w),
          TrackItemCard(
            title: 'المراجعة والإتقان',
            icon: Icons.replay_rounded,
            bg: AppColors.lightPink,
            iconColor: Colors.red,
          ),
        ],
      ),
    );
  }
}