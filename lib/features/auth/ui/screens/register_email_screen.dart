import 'package:flutter/material.dart';
import 'package:wrattel/core/helpers/extensions.dart';
import 'package:wrattel/features/auth/ui/widgets/register/register_email_form_card.dart';

import '../../../../core/routing/routes_name.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/auth_hero.dart';

class RegisterEmailScreen extends StatefulWidget {
  const RegisterEmailScreen({super.key});


  @override
  State<RegisterEmailScreen> createState() => _RegisterEmailScreenState();
}

class _RegisterEmailScreenState extends State<RegisterEmailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _onContinuePressed() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2)); // TODO: BLoC dispatch
    setState(() => _isLoading = false);
    if (!mounted) return;
    context.pushNamed(
        RoutesName.registerOtpScreen,
        arguments: _emailController.text.trim(),
      );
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
            RegisterEmailFormCard(
              formKey: _formKey,
              emailController: _emailController,
              isLoading: _isLoading,
              onContinue: _onContinuePressed,
            ),
          ],
        ),
      ),
    );
  }
}


