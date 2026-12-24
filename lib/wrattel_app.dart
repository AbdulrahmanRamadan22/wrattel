import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/cache/shared_pref.dart';
import 'package:wrattel/core/cache/shared_pref_keys.dart';
import 'package:wrattel/core/di/dependency_injection.dart';
import 'package:wrattel/core/services/app_version_service.dart';
import 'package:wrattel/core/widgets/connectivity_wrapper.dart';
import 'package:wrattel/features/auth/logic/user_global_cubit.dart';
import 'core/routing/on_generate_routes.dart';
import 'core/routing/routes_name.dart';
import 'core/theme/app_theme.dart';

class WrattelApp extends StatefulWidget {
  const WrattelApp({super.key});

  @override
  State<WrattelApp> createState() => _WrattelAppState();
}

class _WrattelAppState extends State<WrattelApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AppVersionService.instance.startConnectivityListener();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppVersionService.instance.checkForUpdate(forceCheck: true);
    });
  }

  @override
  void dispose() {
    AppVersionService.instance.disposeConnectivityListener();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Future<bool> didPopRoute() async {
    if (AppVersionService.instance.isForceUpdateActive) {
      return true;
    }
    return super.didPopRoute();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      AppVersionService.instance.checkForUpdate(
        forceCheck: AppVersionService.instance.isForceUpdateActive,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final String initialRoute =
        SharedPrefHelper.getData(key: SharedPrefKeys.initialRoute) ??
        RoutesName.onBoardingScreen;

    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return BlocProvider(
          create: (context) => getIt<UserGlobalCubit>()..initUser(),
          child: MaterialApp(
            title: "ورتل",
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            // darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.light,
            scrollBehavior: const MaterialScrollBehavior().copyWith(
              physics: const BouncingScrollPhysics(),
            ),
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            onGenerateRoute: onGenerateRoutes,
            initialRoute: initialRoute,
            navigatorKey: RoutesName.navigatorKey,
            builder: (context, child) {
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                child: ConnectivityWrapper(child: child!),
              );
            },
          ),
        );
      },
    );
  }
}
//aboramadan