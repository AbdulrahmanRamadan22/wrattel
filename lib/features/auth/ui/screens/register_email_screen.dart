import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/helpers/extensions.dart';
import 'package:wrattel/core/widgets/show_error_dialog.dart';
import 'package:wrattel/features/auth/ui/widgets/register/register_email_form_card.dart';

import '../../../../core/routing/routes_name.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/show_loading_dialog.dart';
import '../../logic/auth_cubit.dart';
import '../../logic/auth_state.dart';
import '../widgets/auth_hero.dart';

class RegisterEmailScreen extends StatefulWidget {
  const RegisterEmailScreen({super.key});

  @override
  State<RegisterEmailScreen> createState() => _RegisterEmailScreenState();
}

class _RegisterEmailScreenState extends State<RegisterEmailScreen> {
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

  void _onContinuePressed() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().sendOtp(_emailController.text.trim());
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
              greeting: 'انضم إلينا',
              title: 'إنشاء حساب',
              subtitle: 'أدخل بريدك الإلكتروني للبدء في رحلتك القرآنية',
            ),
            BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                return RegisterEmailFormCard(
                  formKey: _formKey,
                  emailController: _emailController,
                  onContinue: _onContinuePressed,
                  isLoading: state is SendOtpLoading,
                );
              },
            ),

            // ── BlocListener ───────────────────────────────────────────────
            _RegisterEmailBlocListener(email: _emailController),
          ],
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
// _RegisterEmailBlocListener
// ════════════════════════════════════════════════════════════════════════════

class _RegisterEmailBlocListener extends StatelessWidget {
  const _RegisterEmailBlocListener({required this.email});

  final TextEditingController email;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is SendOtpSuccess) {
          context.pushNamed(
            RoutesName.registerOtpScreen,
            arguments: email.text.trim(),
          );
        } else if (state is SendOtpFailure) {
          setupErrorState(context, state.error);
        }
      },
      child: const SizedBox.shrink(),
    );
  }
}