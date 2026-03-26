import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/theme/app_colors.dart';
import '../auth_hero.dart';

class ProfileSliverAppBar extends StatelessWidget {
  const ProfileSliverAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 260.h,
      floating: false,
      pinned: true,
      toolbarHeight: kToolbarHeight,
      backgroundColor: AppColors.primaryColor,
      elevation: 0,
      automaticallyImplyLeading: false,
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final isCollapsed = constraints.maxHeight <=
              kToolbarHeight + MediaQuery.of(context).padding.top + 10;

          return FlexibleSpaceBar(
            collapseMode: CollapseMode.pin,
            title: isCollapsed
                ? Text(
                    'أكمل ملفك الشخصي',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      fontFamily: 'Cairo',
                    ),
                  )
                : const SizedBox.shrink(),
            centerTitle: true,
            expandedTitleScale: 1.0,
            background: SafeArea(
              child: AuthHero(
                greeting: 'خطوة أخيرة',
                title: 'أكمل ملفك الشخصي',
                subtitle: 'أدخل بياناتك لإتمام إنشاء الحساب',
              ),
            ),
          );
        },
      ),
    );
  }
}

