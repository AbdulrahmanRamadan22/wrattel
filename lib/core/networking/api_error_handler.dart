import 'package:dio/dio.dart';

import 'api_error_model.dart';

class ApiErrorHandler {
  ApiErrorHandler._();

  static ApiErrorModel handle(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionError:
          return const ApiErrorModel(message: 'تعذر الاتصال بالخادم');
        case DioExceptionType.cancel:
          return const ApiErrorModel(message: 'تم إلغاء الطلب');
        case DioExceptionType.connectionTimeout:
          return const ApiErrorModel(message: 'انتهت مهلة الاتصال');
        case DioExceptionType.receiveTimeout:
          return const ApiErrorModel(message: 'انتهت مهلة استقبال البيانات');
        case DioExceptionType.sendTimeout:
          return const ApiErrorModel(message: 'انتهت مهلة إرسال البيانات');
        case DioExceptionType.unknown:
          return const ApiErrorModel(message: 'تحقق من اتصالك بالإنترنت');
        case DioExceptionType.badResponse:
          return _handleBadResponse(error.response?.data);
        default:
          return const ApiErrorModel(message: 'حدث خطأ غير متوقع');
      }
    }
    return const ApiErrorModel(message: 'حدث خطأ غير متوقع');
  }

  /// Handles 4xx and 5xx responses from the server
  static ApiErrorModel _handleBadResponse(dynamic data) {
    if (data == null) return const ApiErrorModel(message: 'حدث خطأ في الخادم');

    return ApiErrorModel(
      // ── status عندنا String? مش bool ─────────────────────────────────────
      status: data['status']?.toString(),
      message: data['message'] ?? 'حدث خطأ غير متوقع',
      // ── errors بتيجي في data['data'] زي ما اتفقنا ────────────────────────
      errors: data['data'] is List ? data['data'] : null,
    );
  }
}