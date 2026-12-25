import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/di/dependency_injection.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/features/auth/logic/auth_cubit.dart';
import 'package:wrattel/features/auth/ui/screens/complete_profile_screen.dart';
import 'package:wrattel/features/auth/ui/screens/forgot_password_otp_screen.dart';
import 'package:wrattel/features/auth/ui/screens/forgot_password_screen.dart';
import 'package:wrattel/features/auth/ui/screens/login_screen.dart';
import 'package:wrattel/features/auth/ui/screens/register_email_screen.dart';
import 'package:wrattel/features/auth/ui/screens/reset_password_screen.dart';
import 'package:wrattel/features/layout/logic/contact_cubit.dart';
import 'package:wrattel/features/settings/ui/settings_screen.dart';
import 'package:wrattel/features/profile/ui/profile_screen.dart';
import 'package:wrattel/features/teacher/logic/teacher_cubit.dart';
import 'package:wrattel/features/booking/logic/booking_cubit.dart';
import 'package:wrattel/features/teacher/logic/teacher_rating_cubit.dart';
import 'package:wrattel/features/teacher/ui/teachers_screen.dart';
import 'package:wrattel/features/teacher/ui/teacher_profile_screen.dart';
import 'package:wrattel/features/teacher/ui/teacher_cv_screen.dart';
import 'package:wrattel/features/teacher/ui/track_teachers_screen.dart';
import '../../features/Followers/ui/screens/followers_screen.dart';
import '../../features/Followers/ui/screens/confirm_followers_email_screen.dart';
import '../../features/Followers/ui/screens/check_otp_followers_screen.dart';
import '../../features/Followers/ui/screens/add_follower_screen.dart';
import '../../features/Followers/ui/screens/follower_report_screen.dart';
import '../../features/Followers/ui/screens/edit_follower_screen.dart';
import '../../features/Followers/logic/follower_cubit.dart';
import '../../features/Followers/data/models/followers_response.dart';
import '../../features/auth/ui/screens/change_password_screen.dart';
import '../../features/auth/ui/screens/register_otp_screen.dart';
import '../../features/about/about_screen.dart';
import '../../features/terms/terms_screen.dart';
import '../../features/terms/terms_agreement_screen.dart';
import '../../features/privacy/privacy_policy_screen.dart';
import '../../features/booking/ui/booking_history_screen.dart';
import '../../features/home/data/models/join_session_response.dart';
import '../../features/home/logic/home_cubit.dart';
import '../../features/home/ui/home_screen.dart';
import '../../features/home/ui/voice_session_screen.dart';
import '../../features/layout/ui/layout_screen.dart';
import '../../features/onboarding/ui/onboarding_screen.dart';
import '../../features/packages/ui/packages_screen.dart';
import '../../features/quran_recitation/logic/quran_recitation_cubit.dart';
import '../../features/mybalance/ui/balance_screen.dart';
import '../../features/gifting/ui/create_gifting_screen.dart';
import '../../core/widgets/video_player_screen.dart';
import '../../features/contact_us/ui/contact_us_screen.dart';
import '../../features/home/ui/educational_tracks_screen.dart';
import '../../features/home/ui/featured_teachers_screen.dart';
import '../../features/quran_reader/ui/quran_reader_screen.dart';
import '../../features/notifications/ui/notifications_screen.dart';
import '../../features/notifications/logic/notifications_cubit.dart';
import '../../features/packages/data/models/payment_result_model.dart';
import '../../features/packages/ui/payment_result_screen.dart';
import '../../features/packages/ui/payment_webview_screen.dart';
import '../../features/reports/logic/report_cubit.dart';
import '../../features/reports/ui/call_report_screen.dart';
import '../../features/my_sessions/logic/calls_cubit.dart';
import '../../features/my_sessions/ui/my_sessions_screen.dart';

Route<dynamic>? onGenerateRoutes(RouteSettings settings) {
  switch (settings.name) {
    case RoutesName.loginScreen:
      return MaterialPageRoute(
        builder: (_) =>
            BlocProvider.value(value: getIt<AuthCubit>(), child: LoginScreen()),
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

    case RoutesName.profileScreen:
      return MaterialPageRoute(builder: (_) => const ProfileScreen());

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
    case RoutesName.balanceScreen:
      return MaterialPageRoute(builder: (_) => const BalanceScreen());
    case RoutesName.createGiftCardScreen:
      return MaterialPageRoute(builder: (_) => const CreateGiftCardScreen());
    case RoutesName.layoutScreen:
      final initialIndex = settings.arguments as int? ?? 0;
      return MaterialPageRoute(
        builder: (_) => LayoutScreen(initialIndex: initialIndex),
      );
    case RoutesName.homeScreen:
      return MaterialPageRoute(builder: (_) => HomeScreen());
    case RoutesName.teacherScreen:
      return MaterialPageRoute(builder: (_) => TeachersScreen());
    case RoutesName.teacherProfileScreen:
      final args = settings.arguments as Map<String, dynamic>;
      final teacherId = args['teacherId'] as int;
      final initialTabIndex = args['initialTabIndex'] as int? ?? 0;
      return MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: getIt<TeacherCubit>()),
            BlocProvider.value(value: getIt<BookingCubit>()),
            BlocProvider.value(value: getIt<HomeCubit>()),
          ],
          child: TeacherProfileScreen(
            teacherId: teacherId,
            initialTabIndex: initialTabIndex,
          ),
        ),
      );
    case RoutesName.teacherCvScreen:
      final args = settings.arguments as Map<String, dynamic>;
      final pdfUrl = args['pdfUrl'] as String;
      final teacherName = args['teacherName'] as String;
      return MaterialPageRoute(
        builder: (_) =>
            TeacherCvScreen(pdfUrl: pdfUrl, teacherName: teacherName),
      );
    case RoutesName.onBoardingScreen:
      return MaterialPageRoute(builder: (_) => OnboardingScreen());
    case RoutesName.voiceSessionScreen:
      final args = settings.arguments as Map<String, dynamic>;
      final joinResponse = args['joinResponse'] as JoinSessionResponse;
      final sessionId = args['sessionId'] as int;
      final teacherId = args['teacherId'] as int?;
      final teacherName = args['teacherName'] as String?;
      final teacherAvatar = args['teacherAvatar'] as String?;
      final targetType = args['targetType'] as String?;
      final isVideo = args['isVideo'] as bool? ?? false;
      final isPrivateCall = args['isPrivateCall'] as bool? ?? false;
      return MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: getIt<HomeCubit>()),
            BlocProvider.value(value: getIt<QuranRecitationCubit>()),
            BlocProvider.value(value: getIt<BookingCubit>()),
            BlocProvider.value(value: getIt<TeacherCubit>()),
            BlocProvider(create: (context) => getIt<TeacherRatingCubit>()),
          ],
          child: VoiceSessionScreen(
            joinResponse: joinResponse,
            sessionId: sessionId,
            teacherId: teacherId,
            teacherName: teacherName,
            teacherAvatar: teacherAvatar,
            targetType: targetType,
            isVideo: isVideo,
            isPrivateCall: isPrivateCall,
          ),
        ),
      );
    case RoutesName.bookingHistoryScreen:
      return MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: getIt<BookingCubit>(),
          child: const BookingHistoryScreen(),
        ),
      );
    case RoutesName.videoPlayerScreen:
      final args = settings.arguments as Map<String, dynamic>;
      final videoUrl = args['videoUrl'] as String;
      final title = args['title'] as String?;
      return MaterialPageRoute(
        builder: (_) => VideoPlayerScreen(videoUrl: videoUrl, title: title),
      );
    case RoutesName.aboutScreen:
      return MaterialPageRoute(builder: (_) => const AboutScreen());
    case RoutesName.contactUsScreen:
      return MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (context) => getIt<ContactCubit>()..getContactSettings(),
          child: const ContactUsScreen(),
        ),
      );
    case RoutesName.notificationsScreen:
      return MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: getIt<NotificationsCubit>(),
          child: const NotificationsScreen(),
        ),
      );
    case RoutesName.termsScreen:
      return MaterialPageRoute(builder: (_) => const TermsScreen());
    case RoutesName.termsAgreementScreen:
      return MaterialPageRoute(builder: (_) => const TermsAgreementScreen());
    case RoutesName.privacyPolicyScreen:
      return MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen());
    case RoutesName.educationalTracksScreen:
      return MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: getIt<HomeCubit>(),
          child: const EducationalTracksScreen(),
        ),
      );
    case RoutesName.featuredTeachersScreen:
      return MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: getIt<HomeCubit>(),
          child: const FeaturedTeachersScreen(),
        ),
      );
    case RoutesName.quranReaderScreen:
      final initialPage = settings.arguments as int?;
      return MaterialPageRoute(
        builder: (_) => QuranReaderScreen(initialPage: initialPage),
      );
    case RoutesName.trackTeachersScreen:
      final args = settings.arguments as Map<String, dynamic>;
      final trackId = args['trackId'] as int;
      final trackName = args['trackName'] as String;
      return MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: getIt<TeacherCubit>()..getTrackTeachers(trackId, trackName: trackName),
          child: TrackTeachersScreen(trackId: trackId, trackName: trackName),
        ),
      );
    case RoutesName.paymentWebViewScreen:
      final args = settings.arguments as Map<String, dynamic>;
      final paymentUrl = args['paymentUrl'] as String;
      final returnUrl = args['returnUrl'] as String;
      return MaterialPageRoute(
        builder: (_) =>
            PaymentWebViewScreen(paymentUrl: paymentUrl, returnUrl: returnUrl),
      );
    case RoutesName.paymentResultScreen:
      final result = settings.arguments as PaymentResultModel;
      return MaterialPageRoute(
        builder: (_) => PaymentResultScreen(result: result),
      );
    case RoutesName.followersScreen:
      return MaterialPageRoute(builder: (_) => const FollowersScreen());
    case RoutesName.confirmFollowersEmailScreen:
      return MaterialPageRoute(builder: (_) => const ConfirmFollowersEmailScreen());
    case RoutesName.checkOtpFollowersScreen:
      final email = settings.arguments as String;
      return MaterialPageRoute(builder: (_) => CheckOtpFollowersScreen(email: email));
    case RoutesName.addFollowerScreen:
      final email = settings.arguments as String;
      return MaterialPageRoute(builder: (_) => AddFollowerScreen(email: email));
    case RoutesName.followerReportScreen:
      final follower = settings.arguments as FollowerModel;
      return MaterialPageRoute(
        builder: (_) => FollowerReportScreen(follower: follower),
      );
    case RoutesName.editFollowerScreen:
      final follower = settings.arguments as FollowerModel;
      return MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: getIt<FollowerCubit>(),
          child: EditFollowerScreen(follower: follower),
        ),
      );
    case RoutesName.callReportScreen:
      final args = settings.arguments as Map<String, dynamic>;
      final id = (args['id'] ?? args['callId'] ?? args['bookingId']) as int;
      final type = args['type'] as ReportType? ?? ReportType.booking;
      final autoFallback = args['autoFallback'] as bool? ?? false;
      return MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => getIt<ReportCubit>(),
          child: CallReportScreen(
            id: id,
            type: type,
            autoFallback: autoFallback,
            teacherName: args['teacherName'] as String?,
            teacherPhoto: args['teacherPhoto'] as String?,
            sessionDate: args['sessionDate'] as String?,
          ),
        ),
      );
    case RoutesName.mySessionsScreen:
      return MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: getIt<CallsCubit>()..getCalls(isRefresh: true),
          child: const MySessionsScreen(),
        ),
      );
    default:
      return null;
  }
}
