// lib/core/widgets/app_loading_indicator.dart

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({
    super.key,
    this.label,
    this.size = 32,
    this.isCentered = true,
  });

  final String? label;
  final double size;  
  final bool isCentered;

  @override
  Widget build(BuildContext context) {
    final indicator = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            color: AppColors.primaryColor,
            strokeWidth: 2.5,
          ),
        ),
        if (label != null) ...[
          const SizedBox(height: 12),
          Text(
            label!,
            style: TextStyle(fontSize: 12, color: AppColors.textSecondaryColor),
          ),
        ],
      ],
    );

    return isCentered ? Center(child: indicator) : indicator;
  }
}