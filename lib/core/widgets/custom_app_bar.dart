import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../features/home/ui/widgets/home_title.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../widgets/custom_menu_button.dart';
import '../widgets/notification_button.dart';
import '../widgets/page_title.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    this.title,
    this.isHome = false,
    required this.onMenuPressed,
    this.actions,
    this.notificationCount = 0,
  });

  final String? title;
  final bool isHome;
  final VoidCallback onMenuPressed;
  final List<Widget>? actions;
  final int notificationCount;

  @override
  Size get preferredSize => Size.fromHeight(60.h);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      
      elevation: 0,
      backgroundColor: AppColors.backgroundColor,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      titleSpacing: AppDimensions.paddingS.w,
      toolbarHeight: 60.h,
      leadingWidth: 64.w,
      leading: Padding(
        padding: EdgeInsets.only(top: 2.h, bottom: 2.h),
        child: CustomMenuButton(onTap: onMenuPressed),
      ),
      title: Padding(
        padding: EdgeInsets.only(top: 2.h),
        child: isHome ? const HomeTitle() : PageTitle(title: title),
      ),
      centerTitle: false,
      actions: [
        Padding(
          padding: EdgeInsets.only(top: 2.h),
          child: Row(
            children: actions ?? [NotificationButton(count: notificationCount)],
          ),
        ),
      ],
    );
  }
}
