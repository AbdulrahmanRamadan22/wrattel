import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/widgets/app_shimmer.dart';

class HomeShimmer extends StatelessWidget {
  const HomeShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    // We use actual colors that are visible even if shimmer is subtle
    final Color boneColor = Colors.grey[200]!;

    return AppShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          children: [
            SizedBox(height: 20.h),
            
            // Stats Section Skeleton
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  Expanded(child: _buildBox(height: 60.h, radius: 12.r, color: boneColor)),
                  SizedBox(width: 12.w),
                  Expanded(child: _buildBox(height: 60.h, radius: 12.r, color: boneColor)),
                ],
              ),
            ),
            
            SizedBox(height: 16.h),
            
            // Next Session Skeleton
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: _buildBox(height: 70.h, radius: 12.r, color: boneColor),
            ),
            
            SizedBox(height: 16.h),
            
            // Ads Banner Skeleton
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: _buildBox(height: 120.h, radius: 16.r, color: boneColor),
            ),
            
            SizedBox(height: 24.h),
            
            // Live Maqra Skeleton
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: _buildBox(height: 85.h, radius: 12.r, color: boneColor),
            ),
            
            SizedBox(height: 24.h),
            
            // Educational Tracks Section Skeleton
            _buildSectionHeaderSkeleton(boneColor),
            SizedBox(
              height: 80.h,
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 5,
                separatorBuilder: (_, __) => SizedBox(width: 12.w),
                itemBuilder: (_, __) => _buildBox(width: 85.w, height: 80.h, radius: 14.r, color: boneColor),
              ),
            ),
            
            SizedBox(height: 24.h),
            
            // Elite Teachers Section Skeleton
            _buildSectionHeaderSkeleton(boneColor),
            SizedBox(
              height: 100.h,
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 3,
                separatorBuilder: (_, __) => SizedBox(width: 12.w),
                itemBuilder: (_, __) => _buildBox(width: 220.w, height: 100.h, radius: 12.r, color: boneColor),
              ),
            ),
            
            SizedBox(height: 30.h),
          ],
        ),
      ),
    );
  }

  Widget _buildBox({double? width, required double height, required double radius, required Color color}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  Widget _buildSectionHeaderSkeleton(Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildBox(width: 130.w, height: 15.h, radius: 4.r, color: color),
          _buildBox(width: 60.w, height: 12.h, radius: 4.r, color: color),
        ],
      ),
    );
  }
}
