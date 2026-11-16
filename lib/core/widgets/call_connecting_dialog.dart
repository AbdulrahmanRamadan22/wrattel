import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

bool _isCallConnectingDialogOpen = false;

/// هل ديالوج الاتصال مفتوح حالياً؟
bool get isCallConnectingDialogOpen => _isCallConnectingDialogOpen;

/// يعرض ديالوج أنيق ومعبّر أثناء تهيئة المكالمة والاتصال بالمعلم
void showCallConnectingDialog(BuildContext context, {String? teacherName}) {
  if (_isCallConnectingDialogOpen) return;
  _isCallConnectingDialogOpen = true;

  showDialog(
    context: context,
    barrierDismissible: false,
    useRootNavigator: true,
    builder: (dialogContext) => PopScope(
      canPop: false,
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 26.h),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // لوتي أنيميشن للتحميل / الاتصال
              SizedBox(
                width: 110.w,
                height: 110.w,
                child: Lottie.asset(
                  'assets/lottie/loading.json',
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                'جارٍ الاتصال بالمعلم...',
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.sp,
                  color: AppColors.textPrimaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
              Text(
                teacherName != null && teacherName.isNotEmpty
                    ? 'يتم تجهيز غرفة الجلسة مع $teacherName'
                    : 'يتم الآن تجهيز الغرفة وتهيئة الجلسة، لحظات من فضلك...',
                style: AppTextStyles.bodySmall.copyWith(
                  fontSize: 12.sp,
                  color: AppColors.textSecondaryColor,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 14.w,
                    height: 14.w,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primaryColor,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'جاري الدخول للمكالمة',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12.sp,
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  ).then((_) {
    _isCallConnectingDialogOpen = false;
  });
}

/// إغلاق ديالوج الاتصال بأمان إذا كان مفتوحاً
void hideCallConnectingDialog(BuildContext context) {
  if (_isCallConnectingDialogOpen) {
    _isCallConnectingDialogOpen = false;
    try {
      Navigator.of(context, rootNavigator: true).pop();
    } catch (_) {}
  }
}
