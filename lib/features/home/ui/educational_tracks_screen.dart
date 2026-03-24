import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/core/widgets/back_app_bar.dart';
import '../logic/home_cubit.dart';
import '../logic/home_state.dart';
import 'widgets/track_details_bottom_sheet.dart';
import 'widgets/detailed_track_card.dart';

class EducationalTracksScreen extends StatelessWidget {
  const EducationalTracksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tracks = context.read<HomeCubit>().tracks;

    final List<Map<String, dynamic>> designAssets = [
      {
        'bg': const Color(0xFFF0FAF5),
        'iconColor': const Color(0xFF10B981), // More vibrant Emerald
        'icon': Icons.auto_stories_rounded
      },
      {
        'bg': const Color(0xFFECFEFF),
        'iconColor': const Color(0xFF06B6D4), // More vibrant Cyan
        'icon': Icons.mic_external_on_rounded
      },
      {
        'bg': const Color(0xFFF5F3FF),
        'iconColor': const Color(0xFF8B5CF6), // More vibrant Violet
        'icon': Icons.diamond_rounded
      },
      {
        'bg': const Color(0xFFEFF6FF),
        'iconColor': const Color(0xFF3B82F6), // More vibrant Blue
        'icon': Icons.emoji_events_rounded
      },
      {
        'bg': const Color(0xFFFFF1F2),
        'iconColor': const Color(0xFFF43F5E), // More vibrant Rose
        'icon': Icons.auto_awesome_rounded
      },
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        appBar: const BackAppBar(title: 'المسارات التعليمية'),
        body: ListView.builder(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
          itemCount: tracks.length,
          itemBuilder: (context, index) {
            final track = tracks[index];
            final asset = designAssets[index % designAssets.length];
            return InkWell(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => TrackDetailsBottomSheet(
                    track: track,
                    icon: asset['icon'],
                    iconColor: asset['iconColor'],
                  ),
                );
              },
              child: DetailedTrackCard(
                track: track,
                icon: asset['icon'],
                bg: asset['bg'],
                iconColor: asset['iconColor'],
              ),
            );
          },
        ),
      ),
    );
  }
}
