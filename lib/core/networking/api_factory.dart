import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../../core/cache/shared_pref.dart';
import '../../core/cache/shared_pref_keys.dart';
import '../routing/routes_name.dart';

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
      // addDioHeaders();
      addDioInterceptor();
      addTokenInterceptor();
      addAuthInterceptor();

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
    dio?.interceptors.add(
      PrettyDioLogger(
        requestBody: true,
        requestHeader: true,
        responseHeader: true,
      ),
    );
  }

  static void addTokenInterceptor() {
    dio?.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await SharedPrefHelper.getSecuredString(
            key: SharedPrefKeys.token,
          );

          if (token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ),
    );
  }

  static void addAuthInterceptor() {
    dio?.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException e, handler) async {
          if (e.response?.statusCode == 401 ||
              (e.response?.data is Map &&
                  e.response?.data['message'] == 'Unauthenticated.')) {
            // Clear token
            await SharedPrefHelper.removeData(key: SharedPrefKeys.token);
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
}
