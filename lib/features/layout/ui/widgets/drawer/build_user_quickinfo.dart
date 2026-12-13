import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/cache/shared_pref.dart';
import 'package:wrattel/core/cache/shared_pref_keys.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/core/theme/app_dimensions.dart';
import 'package:wrattel/features/auth/logic/user_global_cubit.dart';

import '../../../../../core/theme/app_colors.dart';

class BuildUserQuickInfo extends StatelessWidget {
  const BuildUserQuickInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserGlobalCubit, UserGlobalState>(
      builder: (context, userState) {
        final String userName = userState.userName.isNotEmpty
            ? userState.userName
            : (SharedPrefHelper.getData(key: SharedPrefKeys.userName) ?? 'زائر');
        final String? userPhoto = userState.userPhoto.isNotEmpty
            ? userState.userPhoto
            : SharedPrefHelper.getData(key: SharedPrefKeys.userPhoto);

        return InkWell(
      onTap: () {
        Navigator.pop(context); // Close drawer
        Navigator.pushNamed(context, RoutesName.profileScreen);
      },
      child: Container(
        margin: EdgeInsets.all(AppDimensions.paddingM.w),
        padding: EdgeInsets.all(AppDimensions.paddingM.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white,
              const Color(0xFFF8FAFC),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryColor.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: AppColors.primaryColor.withValues(alpha: 0.1)),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primaryColor.withValues(alpha: 0.2), width: 1.5),
              ),
              child: CircleAvatar(
                radius: 24.r,
                backgroundColor: AppColors.primaryColor.withValues(alpha: 0.1),
                backgroundImage: userPhoto != null && userPhoto.isNotEmpty 
                    ? CachedNetworkImageProvider(userPhoto) 
                    : null,
                child: (userPhoto == null || userPhoto.isEmpty)
                    ? Text(
                        userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                        style: TextStyle(
                          color: AppColors.primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 20.sp,
                        ),
                      )
                    : null,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userName,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF1E293B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      'عرض الملف الشخصي',
                      style: TextStyle(
                        fontSize: 10.sp,
                        color: AppColors.primaryColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.primaryColor.withValues(alpha: 0.5),
              size: 14.sp,
            ),
          ],
        ),
      ),
    );
      },
    );
  }
}
