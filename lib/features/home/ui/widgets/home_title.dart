import 'package:flutter/material.dart';
import 'package:wrattel/core/helpers/extensions.dart';

import '../../../../core/routing/routes_name.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/widgets/custom_avatar.dart';
import '../../../../core/widgets/user_info.dart';

class HomeTitle extends StatelessWidget {
  const HomeTitle({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: () {
            context.pushNamed(RoutesName.profileScreen);  
          },
          child: const CustomAvatar()),
        SizedBox(width: AppDimensions.spaceS),
        const UserInfo(),
      ],
    );
  }
}
