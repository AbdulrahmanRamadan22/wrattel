import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wrattel/features/home/data/models/ads_response.dart';

import '../../../../core/theme/app_colors.dart';

class PromoBannerItem extends StatelessWidget {
  const PromoBannerItem({
    super.key,
    required this.ad,
  });

  final AdModel ad;

  Future<void> _launchUrl(BuildContext context) async {
    if (ad.link == null || ad.link!.isEmpty) return;
    
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text(
            'جاري فتح الرابط، يرجى الانتظار...',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.bold),
          ),
          backgroundColor: AppColors.primaryColor,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        ),
      );

    try {
      final Uri url = Uri.parse(ad.link!);
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تعذر فتح الرابط حالياً')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('حدث خطأ أثناء فتح الرابط')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _launchUrl(context),
      child: Container(
        height: 160.h,
        margin: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 8.0.h),
        decoration: BoxDecoration(
          color: AppColors.borderColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: Hero(
            tag: 'ad_image_${ad.id}',
            child: ad.imageUrl != null && ad.imageUrl!.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: ad.imageUrl!,
                    fit: BoxFit.fill,
                    width: double.infinity,
                    height: double.infinity,
                    placeholder: (context, url) => Container(
                      color: AppColors.borderColor.withValues(alpha: 0.1),
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (context, url, error) => _buildDefaultIcon(),
                  )
                : _buildDefaultIcon(),
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultIcon() {
    return Container(
      color: AppColors.primaryColor.withValues(alpha: 0.1),
      child: Center(
        child: Icon(
          Icons.campaign_rounded,
          color: AppColors.primaryColor,
          size: 48.sp,
        ),
      ),
    );
  }
}
