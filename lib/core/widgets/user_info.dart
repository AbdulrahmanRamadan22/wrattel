import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/features/auth/logic/user_global_cubit.dart';

import '../theme/app_text_styles.dart';

class UserInfo extends StatelessWidget {
  const UserInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserGlobalCubit, UserGlobalState>(
      buildWhen: (previous, current) => previous.userName != current.userName,
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'مرحباً بك،',
              style: AppTextStyles.labelSmall.copyWith(height: 1.2),
            ),
            Text(
              state.userName.isNotEmpty ? state.userName.split(' ').first : 'زائر',
              style: AppTextStyles.labelLarge.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
            ),
          ],
        );
      },
    );
  }
}
