import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/di/dependancy_ingection.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/features/auth/logic/auth_cubit.dart';
import 'package:wrattel/features/auth/ui/screens/complete_profile_screen.dart';
import 'package:wrattel/features/auth/ui/screens/forgot_password_otp_screen.dart';
import 'package:wrattel/features/auth/ui/screens/forgot_password_screen.dart';
import 'package:wrattel/features/auth/ui/screens/login_screen.dart';
import 'package:wrattel/features/auth/ui/screens/register_email_screen.dart';
import 'package:wrattel/features/auth/ui/screens/reset_password_screen.dart';
import 'package:wrattel/features/layout/ui/settings_screen.dart';
import 'package:wrattel/features/teacher/ui/teachers_screen.dart';
import '../../features/auth/ui/screens/change_password_screen.dart';
import '../../features/auth/ui/screens/register_otp_screen.dart';
import '../../features/home/data/models/join_session_response.dart';
import '../../features/home/logic/home_cubit.dart';
import '../../features/home/ui/home_screen.dart';
import '../../features/home/ui/voice_session_screen.dart';
import '../../features/layout/ui/layout_screen.dart';
import '../../features/onboarding/ui/onboarding_screen.dart';
import '../../features/packages/ui/packages_screen.dart';

Route<dynamic>? onGenerateRoutes(RouteSettings settings) {
  switch (settings.name) {
    case RoutesName.loginScreen:
      return MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: getIt<AuthCubit>(),
          child: LoginScreen(),
        ),
      );
    case RoutesName.registerEmailScreen:
      return MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: getIt<AuthCubit>(),
          child: RegisterEmailScreen(),
        ),
      );
    case RoutesName.registerOtpScreen:
      final email = settings.arguments as String;
      return MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: getIt<AuthCubit>(),
          child: RegisterOtpScreen(email: email),
        ),
      );

    case RoutesName.completeProfileScreen:
      final email = settings.arguments as String;
      return MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: getIt<AuthCubit>(),
          child: CompleteProfileScreen(email: email),
        ),
      );

    case RoutesName.forgotPasswordScreen:
      return MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: getIt<AuthCubit>(),
          child: const ForgotPasswordScreen(),
        ),
      );
    case RoutesName.forgotPasswordOtpScreen:
      final email = settings.arguments as String;
      return MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: getIt<AuthCubit>(),
          child: ForgotPasswordOtpScreen(email: email),
        ),
      );
    case RoutesName.resetPasswordScreen:
      final email = settings.arguments as String;
      return MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: getIt<AuthCubit>(),
          child: ResetPasswordScreen(email: email),
        ),
      );

    case RoutesName.settingsScreen:
      return MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: getIt<AuthCubit>(),
          child: const SettingsScreen(),
        ),
      );
    case RoutesName.changePasswordScreen:
      return MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: getIt<AuthCubit>(),
          child: const ChangePasswordScreen(),
        ),
      );

    case RoutesName.packagesScreen:
      return MaterialPageRoute(builder: (_) => const PackagesScreen());
    case RoutesName.layoutScreen:
      return MaterialPageRoute(builder: (_) => LayoutScreen());
    case RoutesName.homeScreen:
      return MaterialPageRoute(builder: (_) => HomeScreen());
    case RoutesName.teacherScreen:
      return MaterialPageRoute(builder: (_) => TeachersScreen());
    case RoutesName.onBoardingScreen:
      return MaterialPageRoute(builder: (_) => OnboardingScreen());
    case RoutesName.voiceSessionScreen:
      final args = settings.arguments as Map<String, dynamic>;
      final joinResponse = args['joinResponse'] as JoinSessionResponse;
      final sessionId = args['sessionId'] as int;
      final teacherName = args['teacherName'] as String?;
      final teacherAvatar = args['teacherAvatar'] as String?;
      return MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: getIt<HomeCubit>(),
          child: VoiceSessionScreen(
            joinResponse: joinResponse,
            sessionId: sessionId,
            teacherName: teacherName,
            teacherAvatar: teacherAvatar,
          ),
        ),
      );
    default:
      return null;
  }
}
