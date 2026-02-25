import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/widgets/app_button.dart';
import '../../../logic/auth_cubit.dart';
import '../../../logic/auth_state.dart';

/// Submit button that reacts to [CompleteRegisterLoading] state only
class CompleteProfileFormBlocBuilder extends StatelessWidget {
  const CompleteProfileFormBlocBuilder({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      buildWhen: (_, current) =>
          current is CompleteRegisterLoading ||
          current is CompleteRegisterSuccess ||
          current is CompleteRegisterFailure,
      builder: (context, state) => AppButton(
        buttonText: 'إنشاء الحساب',
        onPressed: onComplete,
        isLoading: state is CompleteRegisterLoading,
      ),
    );
  }
}