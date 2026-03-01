import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import 'track_item_card.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';

class EducationalTracksList extends StatelessWidget {
  const EducationalTracksList({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (previous, current) => current is GetTracksSuccess || current is GetTracksLoading,
      builder: (context, state) {
        final tracks = context.read<HomeCubit>().tracks;
        
        if (tracks.isEmpty) return const SizedBox.shrink();

        // Standard colors and icons to maintain design parity
        final List<Map<String, dynamic>> designAssets = [
          {'bg': AppColors.lightMint, 'iconColor': AppColors.primaryColor, 'icon': Icons.menu_book_rounded}, // الحفظ
          {'bg': const Color(0xFFE0F2F1), 'iconColor': const Color(0xFF10B981), 'icon': Icons.record_voice_over_rounded}, // تصحيح
          {'bg': const Color(0xFFF3E5F5), 'iconColor': const Color(0xFF7B1FA2), 'icon': Icons.workspace_premium_rounded}, // الإجازة
          {'bg': AppColors.lightBlue, 'iconColor': Colors.blue, 'icon': Icons.child_care_rounded}, // البراعم
          {'bg': AppColors.lightPink, 'iconColor': Colors.red, 'icon': Icons.music_note_rounded}, // المقامات
        ];

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 8.0.h),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(tracks.length, (index) {
                final track = tracks[index];
                // Loop through assets if tracks exceed asset count
                final asset = designAssets[index % designAssets.length];
                
                return Padding(
                  padding: EdgeInsets.only(left: 12.w),
                  child: TrackItemCard(
                    track: track,
                    icon: asset['icon'],
                    bg: asset['bg'],
                    iconColor: asset['iconColor'],
                  ),
                );
              }),
            ),
          ),
        );
      },
    );
  }
}
