import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/features/auth/logic/auth_cubit.dart';
import 'package:wrattel/features/auth/logic/user_global_cubit.dart';

import '../../../../../core/cache/shared_pref.dart';
import '../../../../../core/cache/shared_pref_keys.dart';
import '../../../../../core/widgets/show_error_dialog.dart';
import '../../../logic/auth_state.dart';

class CompleteProfileBlocListener extends StatelessWidget {
  const CompleteProfileBlocListener({super.key, required this.onSuccess});

  final VoidCallback onSuccess;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is CompleteRegisterSuccess) {
          context.read<UserGlobalCubit>().updateUser(
                name: state.response.data.user.name,
                photo: state.response.data.profile.profilePhotoUrl ?? '',
                gender: state.response.data.profile.gender,
                userId: state.response.data.user.id,
              );
          SharedPrefHelper.saveData(
            key: SharedPrefKeys.showWelcomeGift,
            value: true,
          );
          onSuccess();

        } else if (state is CompleteRegisterFailure) {
          setupErrorState(context, state.error);
        }
      },
      child: const SizedBox.shrink(),
    );
  }
}