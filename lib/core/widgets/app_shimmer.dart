import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../theme/app_colors.dart';

/// A reusable shimmer wrapper using Skeletonizer.
/// Reuses existing UI widgets to create high-performance skeleton loaders.
class AppShimmer extends StatelessWidget {
  final Widget child;
  final bool isLoading;
  final bool justifyMultiLineText;

  const AppShimmer({
    super.key,
    required this.child,
    this.isLoading = true,
    this.justifyMultiLineText = true,
  });

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: isLoading,
      justifyMultiLineText: justifyMultiLineText,
      // subtle brand color for the background of skeleton items
      effect: ShimmerEffect(
        baseColor: Colors.grey[200]!,
        highlightColor: Colors.white,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        duration: const Duration(seconds: 2), 
      ),
      child: child,
    );
  }
}
