// import 'dart:async';

// import 'package:flutter/material.dart';
// import 'package:wrattel/core/helpers/extensions.dart';
// import 'package:wrattel/core/routing/routes_name.dart';
// import '../../../../core/theme/app_colors.dart';
// import '../../../../core/widgets/otp/otp_timer_controller.dart';
// import '../widgets/auth_hero.dart';
// import '../widgets/register/otp_form_card.dart';

// class ForgotPasswordOtpScreen extends StatefulWidget {
//   const ForgotPasswordOtpScreen({super.key, required this.email});

//   static const routeName = '/forgot-password-otp';

//   final String email;

//   @override
//   State<ForgotPasswordOtpScreen> createState() =>
//       _ForgotPasswordOtpScreenState();
// }

// class _ForgotPasswordOtpScreenState extends State<ForgotPasswordOtpScreen> {
//   final _pinController = TextEditingController();
//   late final _timerController = OtpTimerController();

//   bool _isLoading = false;
//   bool _isComplete = false;

//   @override
//   void dispose() {
//     _pinController.dispose();
//     _timerController.dispose();
//     super.dispose();
//   }

//   Future<void> _onVerifyPressed() async {
//     if (!_isComplete) return;
//     setState(() => _isLoading = true);
//     await Future.delayed(const Duration(seconds: 2)); // TODO: BLoC dispatch
//     if (mounted) {
//       setState(() => _isLoading = false);
//       context.pushNamed(
//         RoutesName.resetPasswordScreen,
//         arguments: widget.email,
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Scaffold(
//         backgroundColor: AppColors.primaryColor,
//         body: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             const AuthHero(
//               greeting: 'تحقق من بريدك',
//               title: 'رمز التحقق',
//               subtitle: 'أدخل الرمز المكوّن من 4 أرقام',
//             ),
//             OtpFormCard(
//               email: widget.email,
//               pinController: _pinController,
//               timerController: _timerController,
//               isLoading: _isLoading,
//               isComplete: _isComplete,
//               onVerify: _onVerifyPressed,
//               onChanged: (pin) =>
//                   setState(() => _isComplete = pin.length == 4),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

