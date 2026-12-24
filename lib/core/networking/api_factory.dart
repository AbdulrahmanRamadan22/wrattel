import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../../core/cache/shared_pref.dart';
import '../../core/cache/shared_pref_keys.dart';
import '../routing/routes_name.dart';
import '../services/app_version_service.dart';

class DioFactory {
  /// private constructor as I don't want to allow creating an instance of this class
  DioFactory._();

  static Dio? dio;

  static Dio getDio() {
    Duration timeOut = const Duration(seconds: 30);

    if (dio == null) {
      dio = Dio();
      dio!
        ..options.connectTimeout = timeOut
        ..options.receiveTimeout = timeOut
        ..options.headers = {
          'Accept': 'application/json', // ✅ أضف ده
          'Content-Type': 'application/json', // ✅ وده
        };
      addAppVersionInterceptor();
      addTokenInterceptor();
      addDioInterceptor();
      addAuthInterceptor();
      addRateLimitRetryInterceptor();

      return dio!;
    } else {
      return dio!;
    }
  }

  // static void addDioHeaders() async {
  //   dio?.options.headers = {
  //     'Accept': 'application/json',
  //     'Authorization':
  //         'Bearer ${await SharedPrefHelper.getSecuredString(SharedPrefKeys.userToken)}',
  //   };
  // }

  static void setTokenIntoHeaderAfterLogin(String access) {
    dio?.options.headers = {
      'Accept': 'application/json', // ✅ متنساش تحطهم هنا كمان
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $access',
    };
  }

  static void addDioInterceptor() {
    if (!kDebugMode) return;

    dio?.interceptors.add(
      PrettyDioLogger(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
        error: true,
        compact: false,
        maxWidth: 150,
        enabled: kDebugMode,
        logPrint: _debugLogPrint,
      ),
    );
  }

  /// Prints full text via [debugPrint] in <= 850-char chunks so Android logcat
  /// never truncates long responses or drops lines in debug builds.
  static void _debugLogPrint(Object object) {
    const int maxChunk = 850;
    final text = object.toString();
    for (final line in text.split('\n')) {
      if (line.length <= maxChunk) {
        debugPrint(line);
      } else {
        for (int i = 0; i < line.length; i += maxChunk) {
          final end =
              (i + maxChunk < line.length) ? i + maxChunk : line.length;
          debugPrint(line.substring(i, end));
        }
      }
    }
  }

  static void addTokenInterceptor() {
    dio?.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final isVersionCheck = options.path.toLowerCase().contains('app-version');
          if (!isVersionCheck) {
            final token = await SharedPrefHelper.getSecuredString(
              key: SharedPrefKeys.token,
            );

            if (token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          return handler.next(options);
        },
      ),
    );
  }

  /// Sends `X-App-Type`, `X-Platform`, and `X-App-Build` on every request
  /// and intercepts `HTTP 426 Upgrade Required` responses.
  static void addAppVersionInterceptor() {
    dio?.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          await AppVersionService.instance.init();
          options.headers['X-App-Type'] = AppVersionService.instance.appType;
          options.headers['X-Platform'] = AppVersionService.instance.platform;
          final build = AppVersionService.instance.currentBuildString;
          if (build.isNotEmpty) {
            options.headers['X-App-Build'] = build;
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          if (e.response?.statusCode == 426) {
            AppVersionService.instance.handleUpgradeRequired(
              e.response?.data,
            );
          }
          return handler.next(e);
        },
      ),
    );
  }

  static void addAuthInterceptor() {
    dio?.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException e, handler) async {
          final path = e.requestOptions.path.toLowerCase();
          final isAuthRequest = path.contains('/login') ||
              path.contains('/register') ||
              path.contains('/forgot-password') ||
              path.contains('/reset-password') ||
              path.contains('/verify-otp') ||
              path.contains('/send-otp');

          if (!isAuthRequest &&
              (e.response?.statusCode == 401 ||
                  (e.response?.data is Map &&
                      e.response?.data['message'] == 'Unauthenticated.'))) {
            // Clear token
            await SharedPrefHelper.removeSecuredData(key: SharedPrefKeys.token);
            // Redirect to login
            RoutesName.navigatorKey.currentState?.pushNamedAndRemoveUntil(
              RoutesName.loginScreen,
              (route) => false,
            );
          }
          return handler.next(e);
        },
      ),
    );
  }

  /// Automatically retries requests that fail due to rate limiting (HTTP 429 / Too Many Requests)
  static void addRateLimitRetryInterceptor() {
    dio?.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException err, handler) async {
          final is429 = err.response?.statusCode == 429 ||
              (err.response?.data is Map &&
                  (err.response?.data['message']
                          ?.toString()
                          .toLowerCase()
                          .contains('too many') ??
                      false));

          if (is429) {
            int retryCount = err.requestOptions.extra['retry_429_count'] ?? 0;
            const maxRetries = 2;

            if (retryCount < maxRetries) {
              retryCount++;
              err.requestOptions.extra['retry_429_count'] = retryCount;

              // Parse Retry-After header if provided by the backend (in seconds)
              int waitSeconds = retryCount * 2; // 2s on first attempt, 4s on second
              final retryAfterHeader =
                  err.response?.headers.value('retry-after');
              if (retryAfterHeader != null) {
                final parsed = int.tryParse(retryAfterHeader);
                if (parsed != null && parsed > 0 && parsed <= 5) {
                  waitSeconds = parsed;
                }
              }

              await Future.delayed(Duration(seconds: waitSeconds));

              try {
                final response = await dio!.fetch(err.requestOptions);
                return handler.resolve(response);
              } catch (e) {
                if (e is DioException) {
                  return handler.next(e);
                }
              }
            }
          }

          return handler.next(err);
        },
      ),
    );
  }
}
