// lib/core/widgets/app_rating_badge.dart

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AppRatingBadge extends StatelessWidget {
  const AppRatingBadge({
    super.key,
    required this.rating,
    this.iconSize = 14,
  });

  final double rating;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, color: Colors.amber, size: iconSize),
        const SizedBox(width: 2),
        Text(
          rating.toStringAsFixed(1),
          style: TextStyle(
            fontSize: iconSize - 2,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimaryColor,
          ),
        ),
      ],
    );
  }
}