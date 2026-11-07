import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';

class AvatarSelectionSection extends StatelessWidget {
  const AvatarSelectionSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: 50.r,
            backgroundColor: AppColors.borderColor,
            child: Icon(Icons.person_rounded, size: 48.sp, color: AppColors.textSecondaryColor),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderColor),
              ),
              child: Icon(Icons.camera_alt_rounded, color: AppColors.primaryColor, size: 20.sp),
            ),
          ),
        ],
      ),
    );
  }
}
