import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/tracks_response.dart';
import 'track_item_card.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';

class EducationalTracksList extends StatelessWidget {
  const EducationalTracksList({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();
    final tracks = cubit.tracks;
    
    if (tracks.isEmpty && cubit.state is! GetTracksLoading) {
      return const SizedBox.shrink();
    }

    final displayTracks = tracks.isEmpty 
        ? List.generate(5, (index) => TrackModel(id: index, name: 'تجويد وقراءات'))
        : tracks.take(5).toList();

    final List<Map<String, dynamic>> designAssets = [
      {'bg': AppColors.lightMint, 'iconColor': AppColors.primaryColor, 'icon': Icons.menu_book_rounded},
      {'bg': const Color(0xFFE0F2F1), 'iconColor': const Color(0xFF10B981), 'icon': Icons.record_voice_over_rounded},
      {'bg': const Color(0xFFF3E5F5), 'iconColor': const Color(0xFF7B1FA2), 'icon': Icons.workspace_premium_rounded},
      {'bg': AppColors.lightBlue, 'iconColor': Colors.blue, 'icon': Icons.child_care_rounded},
      {'bg': AppColors.lightPink, 'iconColor': Colors.red, 'icon': Icons.music_note_rounded},
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 8.0.h),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: List.generate(displayTracks.length, (index) {
            final track = displayTracks[index];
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
      ),
    );
  }
}
