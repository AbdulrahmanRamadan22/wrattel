import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_text_styles.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool isHome;
  final VoidCallback onMenuPressed;
  final List<Widget>? actions;

  const CustomAppBar({
    super.key,
    this.title,
    this.isHome = false,
    required this.onMenuPressed,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: AppDimensions.elevationNone,
      backgroundColor: AppColors.backgroundColor,
      automaticallyImplyLeading: false,
      surfaceTintColor: Colors.transparent,
      titleSpacing: AppDimensions.paddingM,
      leadingWidth: 65.w,
      leading: _buildMenuButton(),
      title: isHome ? _buildHomeTitle(context) : _buildPageTitle(),
      centerTitle: false,
      actions: actions ?? [_buildNotificationButton()],
    );
  }

  /// Build menu button with primary color background
  Widget _buildMenuButton() {
    return Padding(
      padding: EdgeInsets.only(
        right: 20.w,
        top: AppDimensions.paddingXS,
        bottom: AppDimensions.paddingXS,
      ),
      child: GestureDetector(
        onTap: onMenuPressed,
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.primaryColor,
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Icon(
            Icons.menu_rounded,
            color: AppColors.textOnPrimary,
            size: 26.sp,
          ),
        ),
      ),
    );
  }

  /// Build home title with user avatar and info
  Widget _buildHomeTitle(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigate to ProfileScreen
      },
      child: Row(
        children: [
          _buildUserAvatar(),
          SizedBox(width: AppDimensions.spaceS),
          _buildUserInfo(),
        ],
      ),
    );
  }

  /// Build user avatar with circular border
  Widget _buildUserAvatar() {
    return Container(
      padding: EdgeInsets.all(2.r),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.primaryColor.withValues(alpha: 0.2),
          width: AppDimensions.borderThick,
        ),
      ),
      child: CircleAvatar(
        radius: 18.r,
        backgroundImage: const AssetImage('assets/images/default_avatar.jpg'),
        backgroundColor: AppColors.surfaceColor,
      ),
    );
  }

  /// Build user information (greeting and name)
  Widget _buildUserInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'مرحباً بك،',
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textSecondaryColor,
            height: 1.2,
            // fontFamily: "Cairo",
          ),
        ),
        Text(
          'أحمد محمد',
          style: AppTextStyles.labelLarge.copyWith(
            color: AppColors.textPrimaryColor,
            fontWeight: FontWeight.bold,
            height: 1.2,
            fontFamily: "Cairo",
          ),
        ),
      ],
    );
  }

  /// Build page title for non-home screens
  Widget _buildPageTitle() {
    return Text(
      title ?? '',
      style: AppTextStyles.titleMedium.copyWith(
        color: AppColors.primaryColor,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  /// Build notification button with badge indicator
  Widget _buildNotificationButton() {
    return Padding(
      padding: EdgeInsets.only(left: 20.w),
      child: Container(
        width: 44.w,
        height: 44.w,
        decoration: BoxDecoration(
          color: AppColors.lightMint,
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.primaryColor.withValues(alpha: 0.1),
            width: AppDimensions.borderNormal,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppDimensions.radiusCircular),
            onTap: () {},
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.primaryColor,
                  size: AppDimensions.iconM,
                ),
                _buildNotificationBadge(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Build notification badge (red dot indicator)
  Widget _buildNotificationBadge() {
    return Positioned(
      top: 10.h,
      right: 11.w,
      child: Container(
        width: 8.w,
        height: 8.w,
        decoration: BoxDecoration(
          color: AppColors.errorColor,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.lightMint, width: 1.5),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(50.h);
}
