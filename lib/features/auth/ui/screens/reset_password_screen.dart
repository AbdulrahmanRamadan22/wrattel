import 'package:flutter/material.dart';
import 'package:wrattel/core/helpers/extensions.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/features/auth/ui/screens/reset_password_form_card.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/auth_hero.dart';


class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, required this.email});

  static const routeName = '/reset-password';

  final String email;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;
  String _passwordValue = '';

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _onResetPressed() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    // TODO: BLoC dispatch
    // widget.email
    // _passwordController.text

    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _isLoading = false);
      context.pushReplacementNamed(RoutesName.loginScreen);
    }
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
              greeting: 'تقريباً انتهينا',
              title: 'كلمة مرور جديدة',
              subtitle: 'اختر كلمة مرور قوية لحسابك',
            ),
            ResetPasswordFormCard(
              formKey: _formKey,
              passwordController: _passwordController,
              confirmPasswordController: _confirmPasswordController,
              isPasswordVisible: _isPasswordVisible,
              isConfirmPasswordVisible: _isConfirmPasswordVisible,
              isLoading: _isLoading,
              passwordValue: _passwordValue,
              onTogglePassword: () =>
                  setState(() => _isPasswordVisible = !_isPasswordVisible),
              onToggleConfirmPassword: () => setState(
                  () => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
              onPasswordChanged: (v) =>
                  setState(() => _passwordValue = v ?? ''),
              onReset: _onResetPressed,
            ),
          ],
        ),
      ),
    );
  }
}

