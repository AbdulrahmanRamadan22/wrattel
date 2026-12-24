import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wrattel/core/models/app_version_response.dart';
import 'package:wrattel/core/services/app_version_service.dart';
import 'package:wrattel/core/theme/app_colors.dart';

/// Root-level blocking overlay rendered above [Navigator] so forced updates
/// cannot be dismissed or bypassed via back navigation, 401 redirects, or deep links.
class ForceUpdateOverlay extends StatelessWidget {
  const ForceUpdateOverlay({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppUpdatePrompt?>(
      valueListenable: AppVersionService.instance.forceUpdateNotifier,
      builder: (context, prompt, appChild) {
        if (prompt == null) return appChild!;

        return Stack(
          children: [
            appChild!,
            Positioned.fill(
              child: Stack(
                children: [
                  const ModalBarrier(
                    dismissible: false,
                    color: Colors.black54,
                  ),
                  FocusScope(
                    autofocus: true,
                    child: SafeArea(
                      child: Center(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.symmetric(vertical: 20.h),
                          child: Material(
                            color: Colors.transparent,
                            child: AppUpdateDialog(
                              data: prompt.data,
                              isForce: true,
                              fallbackMessage: prompt.fallbackMessage,
                              wrapInDialog: false,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
      child: child,
    );
  }
}

class AppUpdateDialog extends StatefulWidget {
  const AppUpdateDialog({
    super.key,
    required this.data,
    required this.isForce,
    this.fallbackMessage,
    this.onLaterPressed,
    this.wrapInDialog = true,
  });

  final AppVersionData data;
  final bool isForce;
  final String? fallbackMessage;
  final VoidCallback? onLaterPressed;
  final bool wrapInDialog;

  @override
  State<AppUpdateDialog> createState() => _AppUpdateDialogState();
}

class _AppUpdateDialogState extends State<AppUpdateDialog> {
  bool _isLaunching = false;
  String? _errorMessage;

  List<Uri> _candidateStoreUris() {
    final fallbackUrl = Platform.isIOS
        ? 'https://apps.apple.com/app/id6833256285'
        : 'https://play.google.com/store/apps/details?id=com.wartilstudent.app';

    final candidates = <String>[
      if (widget.data.storeUrl != null) widget.data.storeUrl!.trim(),
      fallbackUrl,
    ];

    final uris = <Uri>[];
    final seen = <String>{};
    for (final raw in candidates) {
      if (raw.isEmpty || !seen.add(raw)) continue;
      final uri = Uri.tryParse(raw);
      if (uri != null &&
          (uri.scheme == 'https' ||
              uri.scheme == 'http' ||
              uri.scheme == 'market' ||
              uri.scheme == 'itms-apps')) {
        uris.add(uri);
      }
    }
    return uris;
  }

  Future<void> _openStore() async {
    if (_isLaunching) return;
    setState(() {
      _isLaunching = true;
      _errorMessage = null;
    });

    try {
      for (final uri in _candidateStoreUris()) {
        try {
          final launched = await launchUrl(
            uri,
            mode: LaunchMode.externalApplication,
          );
          if (launched) return;
        } catch (e) {
          debugPrint('⚠️ AppUpdateDialog launchUrl failed for $uri: $e');
        }
      }

      if (mounted) {
        final isArabic = Localizations.localeOf(context).languageCode != 'en';
        setState(() {
          _errorMessage = isArabic
              ? 'تعذر فتح المتجر، يرجى التحديث يدوياً من المتجر'
              : 'Unable to open the store. Please update manually.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLaunching = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode != 'en';
    final title = widget.data.localizedTitle(isArabic: isArabic);
    final message = widget.data.localizedMessage(
      isArabic: isArabic,
      fallback: widget.fallbackMessage,
    );
    final latestVersion = widget.data.latestVersion?.trim();

    final card = Container(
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
                  widget.isForce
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
          if (_errorMessage != null) ...[
            SizedBox(height: 12.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: AppColors.errorColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12.sp,
                  color: AppColors.errorColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          SizedBox(height: 24.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isLaunching ? null : _openStore,
              icon: _isLaunching
                  ? SizedBox(
                      width: 18.sp,
                      height: 18.sp,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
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
          if (!widget.isForce) ...[
            SizedBox(height: 10.h),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () {
                  Navigator.of(context, rootNavigator: true).pop();
                  widget.onLaterPressed?.call();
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
    );

    if (!widget.wrapInDialog) {
      return Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 420.w),
            child: card,
          ),
        ),
      );
    }

    return PopScope(
      canPop: !widget.isForce,
      child: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
          child: card,
        ),
      ),
    );
  }
}
