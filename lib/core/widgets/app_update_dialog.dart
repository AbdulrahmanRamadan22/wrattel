import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wrattel/core/models/app_version_response.dart';
import 'package:wrattel/core/theme/app_colors.dart';

class AppUpdateDialog extends StatelessWidget {
  const AppUpdateDialog({
    super.key,
    required this.data,
    required this.isForce,
    this.fallbackMessage,
    this.onLaterPressed,
  });

  final AppVersionData data;
  final bool isForce;
  final String? fallbackMessage;
  final VoidCallback? onLaterPressed;

  Future<void> _openStore(BuildContext context) async {
    final fallbackUrl = Platform.isIOS
        ? 'https://apps.apple.com/app/id6833256285'
        : 'https://play.google.com/store/apps/details?id=com.wartilstudent.app';
    final rawUrl = (data.storeUrl != null && data.storeUrl!.trim().isNotEmpty)
        ? data.storeUrl!.trim()
        : fallbackUrl;

    final uri = Uri.tryParse(rawUrl);
    if (uri != null) {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (launched) return;
    }

    if (context.mounted) {
      final isArabic = Localizations.localeOf(context).languageCode != 'en';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isArabic
                ? 'تعذر فتح المتجر، يرجى التحديث يدوياً من المتجر'
                : 'Unable to open the store. Please update manually.',
            style: const TextStyle(fontFamily: 'Cairo', color: Colors.white),
          ),
          backgroundColor: AppColors.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode != 'en';
    final title = data.localizedTitle(isArabic: isArabic);
    final message = data.localizedMessage(
      isArabic: isArabic,
      fallback: fallbackMessage,
    );
    final latestVersion = data.latestVersion?.trim();

    return PopScope(
      canPop: !isForce,
      child: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Container(
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.16),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72.w,
                  height: 72.w,
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withValues(alpha: 0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Container(
                      width: 54.w,
                      height: 54.w,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isForce
                            ? Icons.system_update_rounded
                            : Icons.rocket_launch_rounded,
                        color: Colors.white,
                        size: 28.sp,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 18.h),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 19.sp,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimaryColor,
                  ),
                ),
                if (latestVersion != null && latestVersion.isNotEmpty) ...[
                  SizedBox(height: 8.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: AppColors.primaryColor.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      isArabic
                          ? 'الإصدار الجديد: $latestVersion'
                          : 'New Version: $latestVersion',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
                ],
                SizedBox(height: 14.h),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 13.5.sp,
                    height: 1.6,
                    color: AppColors.textSecondaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 24.h),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _openStore(context),
                    icon: Icon(
                      Icons.download_rounded,
                      color: Colors.white,
                      size: 20.sp,
                    ),
                    label: Text(
                      isArabic ? 'تحديث الآن' : 'Update Now',
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      elevation: 0,
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                  ),
                ),
                if (!isForce) ...[
                  SizedBox(height: 10.h),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(context, rootNavigator: true).pop();
                        onLaterPressed?.call();
                      },
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                      ),
                      child: Text(
                        isArabic ? 'لاحقاً' : 'Later',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondaryColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
