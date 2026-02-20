import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';

enum ExclusivityScenario {
  joiningFoundationWhileInOthers,
  joiningOthersWhileInFoundation,
}

class TrackExclusivityAlert extends StatelessWidget {
  final ExclusivityScenario scenario;

  const TrackExclusivityAlert({super.key, required this.scenario});

  static void show(BuildContext context, ExclusivityScenario scenario) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TrackExclusivityAlert(scenario: scenario),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isFoundationReq = scenario == ExclusivityScenario.joiningFoundationWhileInOthers;

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 40,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 12.h),
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 32.h),
          
          // Premium Icon Container
          Container(
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFF59E0B).withOpacity(0.1),
                  const Color(0xFFD97706).withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isFoundationReq ? Icons.lock_person_rounded : Icons.verified_user_rounded,
              color: const Color(0xFFD97706),
              size: 48.sp,
            ),
          ),
          
          SizedBox(height: 24.h),
          
          // Title
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Text(
              isFoundationReq ? "تنبيه حصرية مسار التأسيس" : "مرحلة التأسيس قائمة حالياً",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimaryColor,
                fontFamily: 'Cairo',
              ),
            ),
          ),
          
          SizedBox(height: 16.h),
          
          // Content Card
          Container(
            margin: EdgeInsets.symmetric(horizontal: 24.w),
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.03),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: AppColors.primaryColor.withOpacity(0.08)),
            ),
            child: Text(
              isFoundationReq
                ? "لأن مسار تأسيس القراءة والكتابة يمثل حجر الزاوية في مسيرتك، فإنه يتطلب تفرغاً وتكريساً كاملاً للجهد. لا يسمح النظام بالاشتراك فيه أثناء انشغالك بمسارات أخرى لضمان تحقيقك لأقصى استفادة وأفضل نتائج."
                : "نظراً لطبيعة مسار التأسيس المكثفة والدقيقة، نكرس كافة جهودنا التعليمية معك في هذه المرحلة. لا يمكن تشتيت الانتباه بمسارات أخرى حالياً حتى يتم اجتياز مرحلة التأسيس بنجاح لضمان جودة استيعاب المهارات الأساسية.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.textSecondaryColor,
                height: 1.6,
                fontFamily: 'Cairo',
              ),
            ),
          ),
          
          SizedBox(height: 32.h),
          
          // Action Button
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: Colors.white,
                minimumSize: Size(double.infinity, 56.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
                elevation: 0,
              ),
              child: Text(
                "فهمت ذلك",
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
          ),
          
          SizedBox(height: 24.h),
          
          // Secondary subtle text
          Text(
            "نسعى دائماً لضمان أفضل تجربة تعليمية لك",
            style: TextStyle(
              fontSize: 11.sp,
              color: AppColors.textSecondaryColor.withOpacity(0.6),
              fontFamily: 'Cairo',
            ),
          ),
          
          SizedBox(height: 32.h),
        ],
      ),
    );
  }
}
