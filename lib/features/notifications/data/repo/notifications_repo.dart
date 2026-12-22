import '../../../../core/networking/api_error_handler.dart';
import '../../../../core/networking/api_result.dart';
import '../../../../core/networking/api_services.dart';
import '../models/notifications_response.dart';

class NotificationsRepo {
  final ApiServices _apiServices;

  NotificationsRepo(this._apiServices);

  Future<ApiResult<NotificationsResponse>> getNotifications(
    int page, {
    int perPage = 15,
    int unreadOnly = 0,
  }) async {
    try {
      final response = await _apiServices.getNotifications(
        page,
        perPage,
        unreadOnly,
      );
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<MarkAsReadResponse>> markAsRead(String notificationId) async {
    try {
      final response = await _apiServices.markAsRead(notificationId);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<MarkAsReadResponse>> markAllAsRead() async {
    try {
      final response = await _apiServices.markAllAsRead();
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<DeleteNotificationResponse>> deleteNotification(
      String notificationId) async {
    try {
      final response = await _apiServices.deleteNotification({
        'notification_id': notificationId,
      });
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<DeleteNotificationResponse>> deleteAllNotifications() async {
    try {
      final response = await _apiServices.deleteAllNotifications();
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }
}
