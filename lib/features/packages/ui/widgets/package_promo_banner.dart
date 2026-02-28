import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Promotional banner at the top of the packages screen.
/// Shows a limited-time offer and a copyable promo code.
class PackagePromoBanner extends StatelessWidget {
  const PackagePromoBanner({super.key});

  static const _promoCode  = 'RATTEL25';
  static const _tagLabel   = 'عرض الصيف المحدود';
  static const _title      = 'استمتع بخصم حتى %25 على الباقات المختارة';
  static const _subtitle   = 'خصومات حصرية لفترة محدودة، ارتقِ بمستواك التعليمي الآن.';

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
      decoration: BoxDecoration(
        color: AppColors.primaryColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _BackgroundCircle(),
          _Content(promoCode: _promoCode),
        ],
      ),
    );
  }
}

// ─── Background Decoration ────────────────────────────────────────────────────

/// Subtle decorative circle in the bottom-left of the banner.
class _BackgroundCircle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: -10.w,
      bottom: -12.h,
      child: Opacity(
        opacity: 0.12,
        child: Container(
          width: 100.w,
          height: 100.w,
          decoration: const BoxDecoration(
            color: AppColors.surfaceColor,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.star_rounded,
            size: 80.sp,
            color: AppColors.primaryColor,
          ),
        ),
      ),
    );
  }
}

// ─── Banner Content ───────────────────────────────────────────────────────────

class _Content extends StatelessWidget {
  const _Content({required this.promoCode});

  final String promoCode;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Limited-time offer tag
        _Tag(label: PackagePromoBanner._tagLabel),
        SizedBox(height: 10.h),

        // Main offer title
        Text(
          PackagePromoBanner._title,
          style: AppTextStyles.titleSmall.copyWith(
            color: AppColors.textOnPrimary,
            fontWeight: FontWeight.w900,
            height: 1.3,
          ),
        ),
        SizedBox(height: 6.h),

        // Subtitle
        Text(
          PackagePromoBanner._subtitle,
          style: AppTextStyles.overline.copyWith(
            color: AppColors.textOnPrimary.withValues(alpha: 0.9),
            fontWeight: FontWeight.w500,
            letterSpacing: 0,
          ),
        ),
        SizedBox(height: 16.h),

        // Promo code pill — right-aligned
        Align(
          alignment: Alignment.centerRight,
          child: GestureDetector(
            onTap: () {
              // TODO: Copy promo code to clipboard
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: AppColors.surfaceColor,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.copy_rounded,
                    size: 13.sp,
                    color: AppColors.primaryColor,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    'كود الخصم: $promoCode',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.primaryColor,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Offer Tag ────────────────────────────────────────────────────────────────

/// Small pill label shown above the banner title.
class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: AppColors.textOnPrimary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Text(
        label,
        style: AppTextStyles.overline.copyWith(
          color: AppColors.textOnPrimary,
          fontWeight: FontWeight.bold,
          letterSpacing: 0,
        ),
      ),
    );
  }
}