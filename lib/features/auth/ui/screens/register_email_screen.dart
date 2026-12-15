import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/helpers/extensions.dart';
import 'package:wrattel/core/widgets/show_error_dialog.dart';
import 'package:wrattel/features/auth/ui/widgets/register/register_email_form_card.dart';

import '../../../../core/routing/routes_name.dart';
import '../../../../core/theme/app_colors.dart';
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
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final authCubit = context.read<AuthCubit>();
    _emailController = TextEditingController(
      text: authCubit.email,
    );
    if (_emailController.text.isEmpty) {
      authCubit.getSavedRegistrationEmail().then((savedEmail) {
        if (mounted && _emailController.text.isEmpty && savedEmail.isNotEmpty) {
          _emailController.text = savedEmail;
        }
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _onContinuePressed() {
    if (!_formKey.currentState!.validate()) return;
    context
        .read<AuthCubit>()
        .startRegistrationWithEmail(_emailController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.primaryColor,
        body: BlocListener<AuthCubit, AuthState>(
          listener: (context, state) {
            if (ModalRoute.of(context)?.isCurrent != true) return;

            if (state is SendOtpLoading || state is ResumeRegistrationLoading) {
              setState(() => _isLoading = true);
            } else if (state is ResumeRegistrationSuccess) {
              setState(() => _isLoading = false);
              context.pushNamed(
                RoutesName.completeProfileScreen,
                arguments: _emailController.text.trim(),
              );
            } else if (state is ResumeRegistrationFailure) {
              setState(() => _isLoading = false);
              setupErrorState(context, state.error);
            } else if (state is SendOtpSuccess ||
                state is SendOtpCooldownActive) {
              setState(() => _isLoading = false);
              context.pushNamed(
                RoutesName.registerOtpScreen,
                arguments: _emailController.text.trim(),
              );
            } else if (state is SendOtpFailure) {
              setState(() => _isLoading = false);
              setupErrorState(context, state.error);
            }
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AuthHero(
                greeting: 'انضم إلينا',
                title: 'إنشاء حساب',
                subtitle: 'أدخل بريدك الإلكتروني للبدء في رحلتك القرآنية',
              ),
              RegisterEmailFormCard(
                formKey: _formKey,
                emailController: _emailController,
                onContinue: _onContinuePressed,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
