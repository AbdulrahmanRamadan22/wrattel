import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final double? borderRadius;
  final VoidCallback? onTap;
  final bool hasBorder;
  final BorderSide? border;
  final double? width;
  final double? height;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.color,
    this.borderRadius,
    this.onTap,
    this.hasBorder = false,
    this.border,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular((borderRadius ?? AppDimensions.radiusL).r);

    return Container(
      width: width,
      height: height,
      margin: margin ?? EdgeInsets.only(bottom: AppDimensions.cardMargin.h),
      decoration: BoxDecoration(
        color: color ?? AppColors.surfaceColor,
        borderRadius: radius,
        border: border != null ? Border.fromBorderSide(border!) : (hasBorder ? Border.all(color: AppColors.borderColor, width: AppDimensions.borderNormal) : null),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowColor,
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: padding ?? EdgeInsets.all(AppDimensions.cardPadding.w),
            child: child,
          ),
        ),
      ),
    );
  }
}