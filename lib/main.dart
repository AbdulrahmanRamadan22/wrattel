import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wrattel/core/cache/shared_pref.dart';
import 'package:wrattel/core/cache/shared_pref_keys.dart';
import 'package:wrattel/core/di/dependency_injection.dart';
import 'package:wrattel/core/helpers/bloc_observer.dart';
import 'package:wrattel/core/helpers/local_notification_service.dart';
import 'package:wrattel/core/routing/routes_name.dart';
import 'package:wrattel/core/services/app_version_service.dart';
import 'package:wrattel/core/services/fcm_service.dart';
import 'package:wrattel/wrattel_app.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'core/localization/localization_manager.dart';

//finish
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await AppVersionService.instance.init();
  await setupGetIt();
  await EasyLocalization.ensureInitialized();
  // To fix texts being hidden bug in flutter_screenutil in release mode.
  await ScreenUtil.ensureScreenSize();

  // Set system UI mode to show overlays (Status bar & Navigation bar)
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
 SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark, 
      statusBarBrightness: Brightness.light,    
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize shared preferences
  await SharedPrefHelper.init();
  await handleInitialRoute();

  // Initialize local notification service (system status-bar banners & channels)
  await LocalNotificationService.init(RoutesName.navigatorKey);

  // Initialize Firebase Cloud Messaging
  await FcmService.instance.init();

  // Initialize bloc
  Bloc.observer = MyBlocObserver();
  runApp(
    EasyLocalization(
      supportedLocales: LocalizationManager.supportedLocales,
      path: LocalizationManager.translationsPath,
      fallbackLocale: LocalizationManager.fallbackLocale,
      startLocale: LocalizationManager.fallbackLocale,
      child: const WrattelApp(),
    ),
  );

  FlutterNativeSplash.remove();
}

Future<String> _resolveInitialRoute() async {
  final String token = await SharedPrefHelper.getSecuredString(
    key: SharedPrefKeys.token,
  );
  final bool onBoardingIsDone =
      SharedPrefHelper.getData(key: SharedPrefKeys.onBoardingIsDone) ?? false;
  if (!onBoardingIsDone) return RoutesName.onBoardingScreen;
  if (token.isNotEmpty) return RoutesName.layoutScreen;
  return RoutesName.loginScreen;
}

Future<void> handleInitialRoute() async {
  final String route = await _resolveInitialRoute();

  await SharedPrefHelper.saveData( 
    key: SharedPrefKeys.initialRoute,
    value: route,
  );

  debugPrint('handleInitialRoute → $route');
}

// f