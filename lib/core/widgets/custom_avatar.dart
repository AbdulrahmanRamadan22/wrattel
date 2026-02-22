import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/core/theme/app_dimensions.dart';

class CustomAvatar extends StatelessWidget {
  const CustomAvatar({super.key, this.imageUrl, this.radius = 18});

  final String? imageUrl;
  final double radius;

  ImageProvider get _image {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return NetworkImage(imageUrl!);
    }
    return const AssetImage('assets/images/default_avatar.jpg');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(2.r),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.primaryColor.withValues(alpha: 0.2),
          width: AppDimensions.borderThick,
        ),
      ),
      child: CircleAvatar(
        radius: radius.r,
        backgroundImage: _image,
        backgroundColor: AppColors.surfaceColor,
      ),
    );
  }
}
