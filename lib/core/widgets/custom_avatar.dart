import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/features/auth/logic/user_global_cubit.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/core/theme/app_dimensions.dart';

class CustomAvatar extends StatelessWidget {
  const CustomAvatar({super.key, this.imageUrl, this.radius = 18});

  final String? imageUrl;
  final double radius;

  ImageProvider _getImage(String? stateUrl, String userName) {
    final effectiveUrl = imageUrl ?? stateUrl;
    if (effectiveUrl != null && effectiveUrl.isNotEmpty) {
      return CachedNetworkImageProvider(effectiveUrl);
    }
    
    final nameForAvatar = userName.isNotEmpty ? userName : 'User';
    return CachedNetworkImageProvider(
        'https://ui-avatars.com/api/?name=$nameForAvatar&background=random');
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserGlobalCubit, UserGlobalState>(
      buildWhen: (previous, current) => previous.userPhoto != current.userPhoto,
      builder: (context, state) {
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
            radius: radius.r,
            backgroundImage: _getImage(state.userPhoto, state.userName),
            backgroundColor: AppColors.surfaceColor,
          ),
        );
      },
    );
  }
}
