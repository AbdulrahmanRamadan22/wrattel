import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:wrattel/features/home/data/models/ads_response.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_colors.dart';

class PromoBannerItem extends StatelessWidget {
  const PromoBannerItem({
    super.key,
    required this.ad,
  });

  final AdModel ad;

  Color _parseColor(String? hexColor) {
    if (hexColor == null || hexColor.isEmpty) return AppColors.primaryColor;
    final buffer = StringBuffer();
    if (hexColor.length == 6 || hexColor.length == 7) buffer.write('ff');
    buffer.write(hexColor.replaceFirst('#', ''));
    try {
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (e) {
      return AppColors.primaryColor;
    }
  }

  void _copyCoupon(BuildContext context, String code) {
    Clipboard.setData(ClipboardData(text: code)).then((_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تم نسخ الكوبون: $code',
            style: AppTextStyles.labelMedium.copyWith(color: Colors.white),
            textAlign: TextAlign.center,
          ),
          backgroundColor: AppColors.primaryColor,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _parseColor(ad.bgColor);
    
    return Container(
      height: 120.h,
      margin: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 8.0.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: bgColor.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Stack(
          children: [
            // Decorative background circles
            PositionDescriptor(
              top: -20,
              right: -20,
              child: CircleAvatar(
                radius: 40.r,
                backgroundColor: Colors.white.withValues(alpha: 0.1),
              ),
            ),
            
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Row(
                children: [
                  // Right side: Text & Coupon (In RTL, Row starts from right)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ad.title ?? '',
                          style: AppTextStyles.labelMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 15.sp,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (ad.subtitle != null && ad.subtitle!.isNotEmpty) ...[
                          SizedBox(height: 2.h),
                          Text(
                            ad.subtitle!,
                            style: AppTextStyles.caption.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 12.sp,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        if (ad.coupon != null) ...[
                          SizedBox(height: 8.h),
                          GestureDetector(
                            onTap: () => _copyCoupon(context, ad.coupon!.code ?? ''),
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    ad.coupon!.code ?? '',
                                    style: AppTextStyles.labelMedium.copyWith(
                                      color: bgColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12.sp,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  SizedBox(width: 6.w),
                                  Icon(Icons.copy_rounded, color: bgColor, size: 14.sp),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  SizedBox(width: 12.w),

                  // Left side: Image or Default Icon
                  Hero(
                    tag: 'ad_image_${ad.id}',
                    child: Container(
                      width: 80.w,
                      height: 80.w,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12.r),
                        child: ad.imageUrl != null && ad.imageUrl!.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: ad.imageUrl!,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white.withValues(alpha: 0.5),
                                  ),
                                ),
                                errorWidget: (context, url, error) => _buildDefaultIcon(),
                              )
                            : _buildDefaultIcon(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultIcon() {
    return Center(
      child: Icon(
        Icons.campaign_rounded,
        color: Colors.white,
        size: 40.sp,
      ),
    );
  }
}

class PositionDescriptor extends StatelessWidget {
  final double? top;
  final double? right;
  final Widget child;

  const PositionDescriptor({super.key, this.top, this.right, required this.child});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      right: right,
      child: child,
    );
  }
}
