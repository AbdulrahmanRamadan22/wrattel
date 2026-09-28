import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/di/dependency_injection.dart';
import 'package:wrattel/features/Followers/logic/follower_cubit.dart';
import 'package:wrattel/features/Followers/ui/widgets/followers_body.dart';
import '../../../../../core/theme/app_colors.dart';

class FollowersScreen extends StatelessWidget {
  const FollowersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: getIt<FollowerCubit>(),
      child: const Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: FollowersBody(),
      ),
    );
  }
}