import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../data/models/package_plan.dart';
import '../package_checkout_screen.dart';

/// Card that displays a single premium package with pricing,
/// features, bonus minutes, and a purchase CTA.
class PremiumPackageCard extends StatelessWidget {
  const PremiumPackageCard({super.key, required this.package});

  final PackagePlan package;

  static const _kRadius = 16.0;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 20.h),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(_kRadius.r),
        border: Border.all(color: AppColors.borderColor, width: 1.5),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_kRadius.r),
        child: Stack(
          children: [
            Column(
              children: [
                _Header(package: package),
                _Body(package: package),
              ],
            ),
            // if (package.hasDiscount) _DiscountBadge(package: package),
          ],
        ),
      ),
    );
  }
}

// ─── Header ──────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({required this.package});

  final PackagePlan package;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(color: const Color(0xFFFAFAFA)),
      child: Row(
        children: [
          // Package tier icon
          Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: AppColors.disabledColor,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(
              Icons.workspace_premium_rounded,
              color: AppColors.iconOnPrimary,
              size: 16.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            package.name,
            style: AppTextStyles.titleSmall.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Body ─────────────────────────────────────────────────────────────────────

class _Body extends StatelessWidget {
  const _Body({required this.package});

  final PackagePlan package;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
      child: Column(
        children: [
          _PriceSection(package: package),
          SizedBox(height: 16.h),
          _InfoBoxesRow(package: package),
          if (package.bonusMinutes > 0) ...[
            SizedBox(height: 10.h),
            _InfoBox(
              icon: Icons.card_giftcard_rounded,
              value: '${package.bonusMinutes}+',
              label: 'دقيقة هدية إضافية',
              color: AppColors.warningColor,
            ),
          ],
          SizedBox(height: 16.h),
          Text(
            package.description,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySmall.copyWith(
              height: 1.5,
              fontSize: 12.sp,
            ),
          ),
          SizedBox(height: 20.h),
          _PurchaseButton(package: package),
        ],
      ),
    );
  }
}

// ─── Price ────────────────────────────────────────────────────────────────────

class _PriceSection extends StatelessWidget {
  const _PriceSection({required this.package});

  final PackagePlan package;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              package.localizedPrice,
              style: AppTextStyles.headlineMedium.copyWith(
                color: AppColors.primaryColor,
                fontWeight: FontWeight.w900,
                fontSize: 24.sp, // Reduced and responsive
                height: 1.5,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─── Info Boxes ───────────────────────────────────────────────────────────────

/// Minutes and validity days shown side by side.
class _InfoBoxesRow extends StatelessWidget {
  const _InfoBoxesRow({required this.package});

  final PackagePlan package;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _InfoBox(
            icon: Icons.access_time_rounded,
            value: '${package.baseMinutes}',
            label: 'دقيقة',
            color: AppColors.primaryColor,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: _InfoBox(
            icon: Icons.calendar_today_rounded,
            value: '${package.validityDays}',
            label: 'يوم',
            color: AppColors.primaryColor,
          ),
        ),
      ],
    );
  }
}

/// Reusable info chip — used for minutes, days, and bonus minutes.
class _InfoBox extends StatelessWidget {
  const _InfoBox({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 18.sp),
          SizedBox(width: 6.w),
          Text(
            value,
            style: AppTextStyles.labelLarge.copyWith(
              color: color,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(width: 4.w),
          Text(label, style: AppTextStyles.labelMedium.copyWith(color: color)),
        ],
      ),
    );
  }
}

// ─── Purchase Button ──────────────────────────────────────────────────────────

class _PurchaseButton extends StatelessWidget {
  const _PurchaseButton({required this.package});

  final PackagePlan package;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      buttonText: 'شراء الباقة الآن',
      prefixIcon: Icon(
        Icons.shopping_bag_rounded,
        size: 20.sp,
        color: AppColors.iconOnPrimary,
      ),
      borderRadius: 12,
      borderColor: Colors.transparent,
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PackageCheckoutScreen(package: package),
        ),
      ),
    );
  }
}

// ─── Discount Badge ───────────────────────────────────────────────────────────

/// Red ribbon badge at the top-left showing the discount percentage.
class _DiscountBadge extends StatelessWidget {
  const _DiscountBadge({required this.package});

  final PackagePlan package;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: AppColors.errorColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16.r),
            bottomRight: Radius.circular(16.r),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.errorColor.withValues(alpha: 0.25),
              blurRadius: 8,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'عرض متميز',
              style: AppTextStyles.overline.copyWith(
                color: AppColors.textOnPrimary,
                fontWeight: FontWeight.bold,
                letterSpacing: 0,
              ),
            ),
            SizedBox(width: 4.w),
            Icon(
              Icons.local_offer_rounded,
              color: AppColors.iconOnPrimary,
              size: 12.sp,
            ),
          ],
        ),
      ),
    );
  }
}
