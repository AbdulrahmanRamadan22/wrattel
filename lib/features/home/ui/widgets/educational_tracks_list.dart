import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../educational_tracks/ui/widgets/track_details_sheet.dart';
import '../../../educational_tracks/data/mock_subscriptions.dart';
import '../../../educational_tracks/ui/widgets/track_subscriptions_sheet.dart';
import '../../../educational_tracks/ui/my_track_dashboard_screen.dart';
import '../../../educational_tracks/data/track_definitions.dart';
import '../../../educational_tracks/ui/widgets/track_exclusivity_alert.dart';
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
    // Show top categories for the home horizontal list
    final displayCategories = [
      TrackCategory.foundation,
      TrackCategory.ijaza,
      TrackCategory.memorization,
      TrackCategory.tajweed,
      TrackCategory.review,
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: displayCategories.map((cat) {
          return Padding(
            padding: EdgeInsets.only(left: 12.w),
            child: _buildTrackCard(context, cat),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTrackCard(BuildContext context, TrackCategory category) {
    return Container(
      width: 85.w,
      height: 85.w,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            category.backgroundColor,
            category.backgroundColor.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            // Check Exclusivity Logic
            bool hasOtherActiveTracks = mockSubscriptions.isNotEmpty;
            bool isEnrolledInFoundation = mockSubscriptions.any((s) => s.packageName.contains('تأسيس'));

            if (category.isExclusive && hasOtherActiveTracks) {
              TrackExclusivityAlert.show(context, ExclusivityScenario.joiningFoundationWhileInOthers);
              return;
            }

            if (!category.isExclusive && isEnrolledInFoundation) {
              TrackExclusivityAlert.show(context, ExclusivityScenario.joiningOthersWhileInFoundation);
              return;
            }

            // Mock Data Logic for Navigation
            List<TrackSubscription> trackSubs = [];
            if (category == TrackCategory.memorization) {
              trackSubs = mockSubscriptions;
            } else if (category == TrackCategory.tajweed && mockSubscriptions.isNotEmpty) {
              trackSubs = [mockSubscriptions.last];
            } else if (category == TrackCategory.ijaza && mockSubscriptions.isNotEmpty) {
              trackSubs = [mockSubscriptions.first];
            }

            if (trackSubs.isEmpty) {
              // Case 0: Not Subscribed -> Show Details/Booking Sheet
              TrackDetailsSheet.show(context, category);
            } else if (trackSubs.length == 1) {
              // Case 1: Single Subscription -> Go Direct to Dashboard
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MyTrackDashboardScreen(trackCategory: category),
                ),
              );
            } else {
               // Case >1: Multiple Subscriptions -> Show Selection Sheet
               TrackSubscriptionsSheet.show(context, category, trackSubs);
            }
          },
          borderRadius: BorderRadius.circular(14.r),
          child: Container(
            padding: EdgeInsets.all(10.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(category.icon, color: category.color, size: 18.sp),
                ),
                SizedBox(height: 8.h),
                Text(
                  category.shortTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10.sp, fontWeight: FontWeight.bold, height: 1.1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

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
