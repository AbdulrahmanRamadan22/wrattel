import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/auth/ui/widgets/app_logo.dart' show AppLogo;

class AuthHero extends StatelessWidget {
  const AuthHero({
    super.key,
    required this.title,
    required this.subtitle,
    this.greeting = 'أهلاً بك',
  });

  final String title;
  final String subtitle;
  final String greeting;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(28.w, 32.h, 28.w, 24.h), // ← قلل الـ padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // ← مهم
          children: [
            const AppLogo(),
            SizedBox(height: 20.h), // ← قلل
            Text(
              greeting,
              style: TextStyle(
                fontSize: 13.sp, // ← قلل
                color: Colors.white.withValues(alpha: 0.8),
                fontFamily: 'Cairo',
                letterSpacing: 1.5,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              title,
              style: TextStyle(
                fontSize: 26.sp, // ← قلل
                fontWeight: FontWeight.w900,
                color: Colors.white,
                fontFamily: 'Cairo',
                height: 1.2,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 13.sp, // ← قلل
                color: Colors.white.withValues(alpha: 0.7),
                fontFamily: 'Cairo',
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}