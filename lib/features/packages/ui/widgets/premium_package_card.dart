import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/packages/ui/package_checkout_screen.dart';
import 'package:wrattel/features/packages/ui/widgets/discount_badge.dart';
import 'package:wrattel/features/packages/ui/widgets/header_package.dart';
import 'package:wrattel/features/packages/ui/widgets/info_box.dart';
import 'package:wrattel/features/packages/ui/widgets/info_boxes_row.dart';
import 'package:wrattel/features/packages/ui/widgets/price_package.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import 'best_seller_badge.dart';
import '../../data/models/package_plan.dart';

/// Card that displays a single premium package with pricing,
/// features, bonus minutes, and a purchase CTA.
class PremiumPackageCard extends StatelessWidget {
  const PremiumPackageCard({super.key, required this.package});

  final PackagePlan package;

  static const _kRadius = 16.0;

  @override
  Widget build(BuildContext context) {
    final bool isBestSeller = package.isBestSeller ?? false;

    return Container(
      margin: EdgeInsets.only(bottom: 20.h),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(_kRadius.r),
        border: Border.all(
          color: isBestSeller ? AppColors.primaryColor : AppColors.borderColor,
          width: isBestSeller ? 2.2 : 1.5,
        ),
        boxShadow: [
          if (isBestSeller)
            BoxShadow(
              color: AppColors.primaryColor.withValues(alpha: 0.12),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(_kRadius.r),
            child: Column(
              children: [
                HeaderPackage(package: package),
                _Body(package: package),
              ],
            ),
          ),
          // Show discount badge if applicable
          if (package.hasDiscount == true) DiscountBadge(package: package),
          // Show best seller badge if applicable
          if (isBestSeller) const BestSellerBadge(),
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.package});

  final PackagePlan package;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Column(
        children: [
          PricePackage(package: package),
          SizedBox(height: 16.h),
          InfoBoxesRow(package: package),
          if ((package.bonusMinutes ?? 0) > 0) ...[
            SizedBox(height: 10.h),
            InfoBox(
              icon: Icons.card_giftcard_rounded,
              value: '${package.bonusMinutes}+',
              label: 'دقيقة هدية إضافية',
              color: AppColors.warningColor,
            ),
          ],
          SizedBox(height: 16.h),
          Text(
            package.description ?? '',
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

