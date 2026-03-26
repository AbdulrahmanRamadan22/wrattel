import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:wrattel/core/theme/app_colors.dart';

class TeacherProfileShimmer extends StatelessWidget {
  const TeacherProfileShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      child: CustomScrollView(
        physics: const NeverScrollableScrollPhysics(),
        slivers: [
          // Header Shimmer
          SliverToBoxAdapter(
            child: Container(
              height: 250.h,
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32.r),
                  bottomRight: Radius.circular(32.r),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 40.h),
                  Container(
                    width: 90.w,
                    height: 90.w,
                    decoration: const BoxDecoration(
                      color: Colors.white24,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Container(
                    width: 150.w,
                    height: 20.h,
                    color: Colors.white24,
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    width: 100.w,
                    height: 15.h,
                    color: Colors.white24,
                  ),
                ],
              ),
            ),
          ),
          
          // Tabs Shimmer
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.w),
              child: Row(
                children: [
                  Expanded(child: Container(height: 45.h, decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12.r)))),
                  SizedBox(width: 12.w),
                  Expanded(child: Container(height: 45.h, decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(12.r)))),
                ],
              ),
            ),
          ),
          
          // Content Shimmer
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => Container(
                  margin: EdgeInsets.only(bottom: 16.h),
                  height: 100.h,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: Colors.grey[100]!),
                  ),
                ),
                childCount: 3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
