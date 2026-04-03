import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'track_details_bottom_sheet.dart';

import '../../data/models/tracks_response.dart';

class TrackItemCard extends StatelessWidget {
  const TrackItemCard({
    super.key,
    required this.track,
    required this.icon,
    required this.bg,
    required this.iconColor,
  });

  final TrackModel track;
  final IconData icon;
  final Color bg;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => TrackDetailsBottomSheet(
            track: track,
            icon: icon,
            iconColor: iconColor,
          ),
        );
      },
      child: Container(
        width: 95.w,
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 12.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [bg, bg.withValues(alpha: 0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(6.w),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: track.iconUrl != null && track.iconUrl!.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: track.iconUrl!,
                    width: 18.sp,
                    height: 18.sp,
                    placeholder: (context, url) => Icon(icon, color: iconColor, size: 18.sp),
                    errorWidget: (context, url, error) => Icon(icon, color: iconColor, size: 18.sp),
                  )
                : Icon(icon, color: iconColor, size: 18.sp),
          ),
          SizedBox(height: 8.h),
          Expanded(
            child: Center(
              child: Text(
                track.name ?? '',
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.visible, // let it be responsive
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }
}
