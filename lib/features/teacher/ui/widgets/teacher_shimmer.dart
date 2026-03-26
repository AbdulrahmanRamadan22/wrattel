import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:wrattel/core/theme/app_colors.dart';

class TeacherShimmer extends StatelessWidget {
  const TeacherShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Skeletonizer(
          enabled: true,
          child: ListView.builder(
            itemCount: 5,
            padding: EdgeInsets.symmetric(vertical: 8.h),
            itemBuilder: (context, index) => Container(
              margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 50.w,
                        height: 50.w,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(width: 100.w, height: 12.h, color: Colors.grey[300]),
                            SizedBox(height: 8.h),
                            Container(width: 150.w, height: 10.h, color: Colors.grey[300]),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  Row(
                    children: [
                      Expanded(child: Container(height: 35.h, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(12.r)))),
                      SizedBox(width: 12.w),
                      Expanded(child: Container(height: 35.h, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(12.r)))),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(width: 60.w, height: 15.h, color: Colors.grey[300]),
                      Container(width: 100.w, height: 35.h, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(12.r))),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const Center(
          child: CircularProgressIndicator(
            color: AppColors.primaryColor,
          ),
        ),
      ],
    );
  }
}
