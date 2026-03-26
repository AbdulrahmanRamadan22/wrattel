import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.buttonText,
    this.textStyle,
    this.onPressed,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.borderWidth = 1.0,
    this.buttonWidth,
    this.buttonHeight,
    this.horizontalPadding,
    this.verticalPadding,
    this.prefixIcon,
    this.suffixIcon,
    this.iconSpacing,
    this.isLoading = false,
  });

  // ─── Content ───────────────────────────────────────────────────────────────
  final String buttonText;
  final TextStyle? textStyle;         // ← optional مع default
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final double? iconSpacing;
  final bool isLoading;

  // ─── Style ─────────────────────────────────────────────────────────────────
  final Color? backgroundColor;
  final Color? borderColor;
  final double? borderRadius;
  final double borderWidth;
  final double? buttonWidth;
  final double? buttonHeight;
  final double? horizontalPadding;
  final double? verticalPadding;

  // ─── Action ────────────────────────────────────────────────────────────────
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: isLoading ? null : onPressed,
      style: ButtonStyle(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: WidgetStatePropertyAll(
          backgroundColor ?? AppColors.primaryColor,
        ),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius ?? 16.0),
            side: BorderSide(
              color: borderColor ?? AppColors.borderColor,
              width: borderWidth,
            ),
          ),
        ),
        padding: WidgetStateProperty.all(
          EdgeInsets.symmetric(
            horizontal: horizontalPadding?.w ?? 12.w,
            vertical: verticalPadding?.h ?? 14.h,
          ),
        ),
        fixedSize: WidgetStateProperty.all(
          Size(buttonWidth?.w ?? double.maxFinite, buttonHeight ?? 50.h),
        ),
      ),
      child: isLoading ? _buildLoader() : _buildContent(),
    );
  }

  Widget _buildContent() {
    final spacing = SizedBox(width: iconSpacing?.w ?? 8.w);
    final effectiveStyle = textStyle ?? AppTextStyles.buttonLarge; // ← default

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (prefixIcon != null) ...[prefixIcon!, spacing],
        Text(buttonText, style: effectiveStyle),
        if (suffixIcon != null) ...[spacing, suffixIcon!],
      ],
    );
  }

  Widget _buildLoader() {
    final effectiveStyle = textStyle ?? AppTextStyles.buttonLarge;

    return SizedBox(
      width: 20.w,
      height: 20.w,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: effectiveStyle.color ?? Colors.white,
      ),
    );
  }
}