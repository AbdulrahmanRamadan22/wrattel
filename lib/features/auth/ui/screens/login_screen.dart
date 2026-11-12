import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/helpers/extensions.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/core/widgets/show_error_dialog.dart';
import 'package:wrattel/features/auth/data/models/login_request.dart';
import 'package:wrattel/features/auth/logic/auth_cubit.dart';
import 'package:wrattel/features/auth/logic/auth_state.dart';
import 'package:wrattel/features/auth/ui/widgets/auth_hero.dart';
import 'package:wrattel/features/auth/ui/widgets/login_form_card.dart';
import 'package:wrattel/features/auth/logic/user_global_cubit.dart';

import '../../../../core/theme/app_colors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _togglePasswordVisibility() =>
      setState(() => _isPasswordVisible = !_isPasswordVisible);

  void _onLoginPressed() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthCubit>().login(
          LoginRequest(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.primaryColor,
        body: BlocListener<AuthCubit, AuthState>(
          listener: (context, state) {
            if (state is LoginLoading) {
              setState(() => _isLoading = true);
            } else if (state is LoginSuccess) {
              setState(() => _isLoading = false);
              context.read<UserGlobalCubit>().updateUser(
                    name: state.response.data.user.name,
                    photo: state.response.data.profile.profilePhotoUrl ?? '',
                    gender: state.response.data.profile.gender,
                    userId: state.response.data.user.id,
                  );
              context.pushReplacementNamed(RoutesName.layoutScreen);
            } else if (state is LoginFailure) {
              setState(() => _isLoading = false);
              setupErrorState(context, state.error);
            }
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthHero(
                title: 'تسجيل الدخول',
                subtitle: 'سجّل دخولك للمتابعة في رحلتك القرآنية',
              ),
              LoginFormCard(
                formKey: _formKey,
                emailController: _emailController,
                passwordController: _passwordController,
                isPasswordVisible: _isPasswordVisible,
                onTogglePassword: _togglePasswordVisibility,
                onLogin: _onLoginPressed,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
