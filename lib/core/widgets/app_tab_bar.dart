// lib/core/widgets/app_tab_bar.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';

class AppTabBar extends StatelessWidget {
  const AppTabBar({
    super.key,
    required this.tabs,
    this.controller,
    this.backgroundColor,
    this.indicatorColor,
    this.labelColor,
    this.unselectedLabelColor,
  });

  final List<String> tabs;
  final TabController? controller;
  final Color? backgroundColor;
  final Color? indicatorColor;
  final Color? labelColor;
  final Color? unselectedLabelColor;

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.lightMint;
    final indicator = indicatorColor ?? AppColors.primaryColor;
    final label = labelColor ?? Colors.white;
    final unselected = unselectedLabelColor ?? AppColors.textSecondaryColor;

    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 0),
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: TabBar(
        controller: controller,
        indicator: BoxDecoration(
          color: indicator,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: indicator.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        labelColor: label,
        unselectedLabelColor: unselected,
        labelStyle: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 13.sp,
          fontFamily: 'Cairo',
        ),
        unselectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13.sp,
          fontFamily: 'Cairo',
        ),
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        splashFactory: NoSplash.splashFactory,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        tabs: tabs.map((t) => Tab(text: t)).toList(),
      ),
    );
  }
}
