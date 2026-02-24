import 'package:flutter/material.dart';
import 'package:wrattel/core/helpers/extensions.dart';
import '../../../../core/routing/routes_name.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/otp/otp_timer_controller.dart';
import '../widgets/auth_hero.dart';
import '../widgets/register/otp_form_card.dart';

class RegisterOtpScreen extends StatefulWidget {
  const RegisterOtpScreen({super.key, required this.email});

  static const routeName = '/register-otp';

  final String email;

  @override
  State<RegisterOtpScreen> createState() => _RegisterOtpScreenState();
}

class _RegisterOtpScreenState extends State<RegisterOtpScreen> {
  final _pinController = TextEditingController();
  late final _timerController = OtpTimerController();

  bool _isLoading = false;
  bool _isComplete = false;

  @override
  void dispose() {
    _pinController.dispose();
    _timerController.dispose();
    super.dispose();
  }

Future<void> _onVerifyPressed() async {
  if (!_isComplete) return;
  setState(() => _isLoading = true);
  await Future.delayed(const Duration(seconds: 2)); // TODO: BLoC dispatch
  if (mounted) {
    setState(() => _isLoading = false);
    context.pushNamed(
      RoutesName.completeProfileScreen,
      arguments: widget.email, // ← بيبعت الإيميل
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
              greeting: 'تحقق من بريدك',
              title: 'رمز التحقق',
              subtitle: 'أدخل الرمز المكوّن من 4 أرقام',
            ),
            OtpFormCard(
              email: widget.email,
              pinController: _pinController,
              timerController: _timerController,
              isLoading: _isLoading,
              isComplete: _isComplete,
              onVerify: _onVerifyPressed,
              onChanged: (pin) =>
                  setState(() => _isComplete = pin.length == 4),
            ),
          ],
        ),
      ),
    );
  }
}


