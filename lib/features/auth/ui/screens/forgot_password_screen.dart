import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/helpers/extensions.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/features/auth/ui/widgets/forgot_password_form_card.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_form_field.dart';
import '../widgets/auth_hero.dart';


class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  static const routeName = '/forgot-password';

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _onSendPressed() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2)); // TODO: BLoC dispatch
    if (mounted) {
      setState(() => _isLoading = false);
      context.pushNamed(
        RoutesName.forgotPasswordOtpScreen,
        arguments: _emailController.text.trim(),
      );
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
              greeting: 'لا تقلق',
              title: 'نسيت كلمة المرور؟',
              subtitle: 'أدخل بريدك وسنرسل لك رمز التحقق',
            ),
            ForgotPasswordFormCard(
              formKey: _formKey,
              emailController: _emailController,
              isLoading: _isLoading,
              onSend: _onSendPressed,
            ),
          ],
        ),
      ),
    );
  }
}

  

 