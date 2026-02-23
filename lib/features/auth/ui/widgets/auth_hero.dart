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
        padding: EdgeInsets.fromLTRB(28.w, 40.h, 28.w, 36.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppLogo(),
            SizedBox(height: 28.h),
            Text(
              greeting,
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.white.withValues(alpha: 0.8),
                fontFamily: 'Cairo',
                letterSpacing: 1.5,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              title,
              style: TextStyle(
                fontSize: 30.sp,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                fontFamily: 'Cairo',
                height: 1.2,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.white.withValues(alpha: 0.7),
                fontFamily: 'Cairo',
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
