import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_font_weight.dart';

class AppTextStyles {
  AppTextStyles._();

  // ─── Display ──────────────────────────────────────────────────────────────

  static const TextStyle displayLarge = TextStyle(
    fontSize: 48,
    fontWeight: AppFontWeight.bold,
    height: 1.2,
  );
  static const TextStyle displayMedium = TextStyle(
    fontSize: 40,
    fontWeight: AppFontWeight.bold,
    height: 1.2,
  );
  static const TextStyle displaySmall = TextStyle(
    fontSize: 36,
    fontWeight: AppFontWeight.bold,
    height: 1.2,
  );

  // ─── Headline ─────────────────────────────────────────────────────────────

  static const TextStyle headlineLarge = TextStyle(
    fontSize: 32,
    fontWeight: AppFontWeight.bold,
    height: 1.3,
    color: AppColors.textPrimaryColor,
  );
  static const TextStyle headlineMedium = TextStyle(
    fontSize: 28,
    fontWeight: AppFontWeight.bold,
    height: 1.3,
    color: AppColors.textPrimaryColor,
  );
  static const TextStyle headlineSmall = TextStyle(
    fontSize: 24,
    fontWeight: AppFontWeight.semiBold,
    height: 1.3,
    color: AppColors.textPrimaryColor,
  );

  // ─── Title ────────────────────────────────────────────────────────────────

  static const TextStyle titleLarge = TextStyle(
    fontSize: 22,
    fontWeight: AppFontWeight.semiBold,
    height: 1.4,
    color: AppColors.textPrimaryColor,
  );
  static const TextStyle titleMedium = TextStyle(
    fontSize: 20,
    fontWeight: AppFontWeight.medium,
    height: 1.4,
    color: AppColors.textPrimaryColor,
  );
  static const TextStyle titleSmall = TextStyle(
    fontSize: 18,
    fontWeight: AppFontWeight.medium,
    height: 1.4,
    color: AppColors.textPrimaryColor,
  );

  // ─── Body ─────────────────────────────────────────────────────────────────

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 18,
    fontWeight: AppFontWeight.regular,
    height: 1.6,
    color: AppColors.textPrimaryColor,
  );
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 16,
    fontWeight: AppFontWeight.regular,
    height: 1.6,
    color: AppColors.textPrimaryColor,
  );
  static const TextStyle bodySmall = TextStyle(
    fontSize: 14,
    fontWeight: AppFontWeight.regular,
    height: 1.6,
    color: AppColors.textSecondaryColor,
  );

  // ─── Label ────────────────────────────────────────────────────────────────

  static const TextStyle labelLarge = TextStyle(
    fontSize: 16,
    fontWeight: AppFontWeight.medium,
    height: 1.4,
    letterSpacing: 0.5,
    color: AppColors.textPrimaryColor,
  );
  static const TextStyle labelMedium = TextStyle(
    fontSize: 14,
    fontWeight: AppFontWeight.medium,
    height: 1.4,
    letterSpacing: 0.5,
    color: AppColors.textPrimaryColor,
  );
  static const TextStyle labelSmall = TextStyle(
    fontSize: 12,
    fontWeight: AppFontWeight.medium,
    height: 1.4,
    letterSpacing: 0.5,
    color: AppColors.textSecondaryColor,
  );

  // ─── Button ───────────────────────────────────────────────────────────────

  static const TextStyle buttonLarge = TextStyle(
    fontSize: 18,
    fontWeight: AppFontWeight.semiBold,
    height: 1,
    letterSpacing: 0.5,
    color: AppColors.textOnPrimary,
  );
  static const TextStyle buttonMedium = TextStyle(
    fontSize: 16,
    fontWeight: AppFontWeight.semiBold,
    height: 1,
    letterSpacing: 0.5,
    color: AppColors.textOnPrimary,
  );
  static const TextStyle buttonSmall = TextStyle(
    fontSize: 14,
    fontWeight: AppFontWeight.semiBold,
    height: 1,
    letterSpacing: 0.5,
    color: AppColors.textOnPrimary,
  );

  // ─── Special ──────────────────────────────────────────────────────────────

  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: AppFontWeight.regular,
    height: 1.4,
    color: AppColors.textHintColor,
  );
  static const TextStyle overline = TextStyle(
    fontSize: 10,
    fontWeight: AppFontWeight.regular,
    height: 1.4,
    letterSpacing: 1.5,
    color: AppColors.textHintColor,
  );
  static const TextStyle hint = TextStyle(
    fontSize: 14,
    fontWeight: AppFontWeight.regular,
    height: 1.5,
    color: AppColors.textHintColor,
  );
  static const TextStyle link = TextStyle(
    fontSize: 16,
    fontWeight: AppFontWeight.medium,
    height: 1.5,
    color: AppColors.primaryColor,
    decoration: TextDecoration.underline,
  );
  static const TextStyle error = TextStyle(
    fontSize: 14,
    fontWeight: AppFontWeight.regular,
    height: 1.4,
    color: AppColors.errorColor,
  );
  static const TextStyle success = TextStyle(
    fontSize: 14,
    fontWeight: AppFontWeight.regular,
    height: 1.4,
    color: AppColors.successColor,
  );
  static const TextStyle warning = TextStyle(
    fontSize: 14,
    fontWeight: AppFontWeight.regular,
    height: 1.4,
    color: AppColors.warningColor,
  );

  // ─── TextTheme ────────────────────────────────────────────────────────────

  static const TextTheme textTheme = TextTheme(
    displayLarge: displayLarge,
    displayMedium: displayMedium,
    displaySmall: displaySmall,
    headlineLarge: headlineLarge,
    headlineMedium: headlineMedium,
    headlineSmall: headlineSmall,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    titleSmall: titleSmall,
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelLarge: labelLarge,
    labelMedium: labelMedium,
    labelSmall: labelSmall,
  );
}