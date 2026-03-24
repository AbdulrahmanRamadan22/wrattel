// lib/core/widgets/app_rating_badge.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_colors.dart';

class AppRatingBadge extends StatelessWidget {
  const AppRatingBadge({
    super.key,
    required this.rating,
    this.iconSize = 14,
    this.backgroundColor,
    this.horizontalPadding,
  });

  final double rating;
  final double iconSize;
  final Color? backgroundColor;
  final double? horizontalPadding;

  @override
  Widget build(BuildContext context) {
    Widget content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, color: Colors.amber, size: iconSize),
        const SizedBox(width: 2),
        Text(
          rating.toStringAsFixed(1),
          style: TextStyle(
            fontSize: iconSize - 2.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimaryColor,
          ),
        ),
      ],
    );

    if (backgroundColor != null) {
      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding ?? 6.w,
          vertical: 2.h,
        ),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: content,
      );
    }

    return content;
  }
}