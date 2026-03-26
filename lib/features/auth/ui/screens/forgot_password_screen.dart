import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/helpers/extensions.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/core/widgets/show_error_dialog.dart';
import 'package:wrattel/core/widgets/show_loading_dialog.dart';
import 'package:wrattel/features/auth/logic/auth_cubit.dart';
import 'package:wrattel/features/auth/logic/auth_state.dart';
import 'package:wrattel/features/auth/ui/widgets/forgot_password_form_card.dart';

import '../../../../core/theme/app_colors.dart';
import '../widgets/auth_hero.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  static const routeName = '/forgot-password';

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(
      text: context.read<AuthCubit>().email,
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _onSendPressed() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().forgotPassword(_emailController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.primaryColor,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AuthHero(
              greeting: 'لا تقلق',
              title: 'نسيت كلمة المرور؟',
              subtitle: 'أدخل بريدك وسنرسل لك رمز التحقق',
            ),
            ForgotPasswordFormCard(
              formKey: _formKey,
              emailController: _emailController,
              onSend: _onSendPressed,
            ),

            // ── BlocListener ────────────────────────────────────────────────
            _ForgotPasswordBlocListener(email: _emailController),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// _ForgotPasswordBlocListener
// ════════════════════════════════════════════════════════════════════════════

class _ForgotPasswordBlocListener extends StatelessWidget {
  const _ForgotPasswordBlocListener({required this.email});

  final TextEditingController email;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is ForgotPasswordLoading) {
          showLoadingDialog(context);
        } else if (state is ForgotPasswordSuccess) {
          context.pop(); // dismiss loading
          context.pushNamed(
            RoutesName.forgotPasswordOtpScreen,
            arguments: email.text.trim(),
          );
        } else if (state is ForgotPasswordFailure) {
          context.pop(); // dismiss loading
          setupErrorState(context, state.error);
        }
      },
      child: const SizedBox.shrink(),
    );
  }
}