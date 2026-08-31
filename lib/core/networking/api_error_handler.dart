import 'package:dio/dio.dart';

import 'api_error_model.dart';

class ApiErrorHandler {
  ApiErrorHandler._();

  static ApiErrorModel handle(dynamic error) {
    if (error is DioException) {
      if (error.response?.statusCode == 429) {
        return const ApiErrorModel(
          status: '429',
          message: 'تم تجاوز الحد المسموح به من الطلبات، يرجى الانتظار قليلاً والمحاولة مرة أخرى.',
        );
      }

      switch (error.type) {
        case DioExceptionType.connectionError:
          return const ApiErrorModel(message: 'تعذر الاتصال بالخادم، يرجى التحقق من الشبكة');
        case DioExceptionType.cancel:
          return const ApiErrorModel(message: 'تم إلغاء الطلب');
        case DioExceptionType.connectionTimeout:
          return const ApiErrorModel(message: 'انتهت مهلة الاتصال بالخادم');
        case DioExceptionType.receiveTimeout:
          return const ApiErrorModel(message: 'انتهت مهلة استقبال البيانات');
        case DioExceptionType.sendTimeout:
          return const ApiErrorModel(message: 'انتهت مهلة إرسال البيانات');
        case DioExceptionType.unknown:
          return const ApiErrorModel(message: 'تحقق من اتصالك بالإنترنت');
        case DioExceptionType.badResponse:
          return _handleBadResponse(
            error.response?.data,
            error.response?.statusCode,
          );
        default:
          return const ApiErrorModel(message: 'حدث خطأ غير متوقع');
      }
    } else if (error is ApiErrorModel) {
      return error;
    }
    return const ApiErrorModel(message: 'حدث خطأ غير متوقع');
  }

  /// Handles 4xx and 5xx responses from the server
  static ApiErrorModel _handleBadResponse(dynamic data, int? statusCode) {
    if (statusCode == 429) {
      return const ApiErrorModel(
        status: '429',
        message: 'تم تجاوز الحد المسموح به من الطلبات، يرجى الانتظار قليلاً والمحاولة مرة أخرى.',
      );
    }

    if (statusCode != null && statusCode >= 500) {
      return const ApiErrorModel(
        status: '500',
        message: 'حدث خطأ في الخادم، يرجى المحاولة لاحقاً.',
      );
    }

    if (data == null) {
      return ApiErrorModel(
        status: statusCode?.toString(),
        message: _getDefaultMessageForStatus(statusCode),
      );
    }

    if (data is Map) {
      String? rawMsg = data['message']?.toString() ?? data['error']?.toString();

      if (rawMsg != null) {
        final lower = rawMsg.toLowerCase();
        if (lower.contains('too many attempts') ||
            lower.contains('too many requests') ||
            lower.contains('throttle')) {
          rawMsg = 'تم تجاوز الحد المسموح به من الطلبات، يرجى الانتظار قليلاً والمحاولة مرة أخرى.';
        }
      }

      return ApiErrorModel(
        status: data['status']?.toString() ?? statusCode?.toString(),
        message: rawMsg ?? _getDefaultMessageForStatus(statusCode),
        errors: data['errors'] is Map
            ? Map<String, dynamic>.from(data['errors'])
            : null,
      );
    }

    if (data is String) {
      final lower = data.toLowerCase();
      if (lower.contains('too many attempts') ||
          lower.contains('too many requests') ||
          lower.contains('throttle')) {
        return const ApiErrorModel(
          status: '429',
          message: 'تم تجاوز الحد المسموح به من الطلبات، يرجى الانتظار قليلاً والمحاولة مرة أخرى.',
        );
      }
    }

    return ApiErrorModel(
      status: statusCode?.toString(),
      message: _getDefaultMessageForStatus(statusCode),
    );
  }

  static String _getDefaultMessageForStatus(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'طلب غير صالح، يرجى التأكد من صحة البيانات المدخلة.';
      case 401:
        return 'انتهت صلاحية الجلسة، يرجى تسجيل الدخول مرة أخرى.';
      case 403:
        return 'غير مصرح لك بالوصول إلى هذا المحتوى.';
      case 404:
        return 'البيانات المطلوبة غير متوفرة.';
      case 422:
        return 'بيانات الإدخال غير صحيحة، يرجى التحقق.';
      case 429:
        return 'تم تجاوز الحد المسموح به من الطلبات، يرجى الانتظار قليلاً والمحاولة مرة أخرى.';
      case 500:
      case 502:
      case 503:
      case 504:
        return 'حدث خطأ في الخادم، يرجى المحاولة في وقت لاحق.';
      default:
        return 'حدث خطأ غير متوقع، يرجى المحاولة مرة أخرى.';
    }
  }
}