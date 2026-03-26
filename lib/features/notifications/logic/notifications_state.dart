import '../../../../core/networking/api_error_model.dart';
import '../data/models/notifications_response.dart';

sealed class NotificationsState {
  const NotificationsState();
}

class NotificationsInitial extends NotificationsState {
  const NotificationsInitial();
}

class NotificationsLoading extends NotificationsState {
  const NotificationsLoading();
}

class NotificationsSuccess extends NotificationsState {
  final List<NotificationModel> notifications;
  final bool hasMore;
  final int unreadCount;

  const NotificationsSuccess(
    this.notifications, {
    this.hasMore = false,
    this.unreadCount = 0,
  });
}

class NotificationsError extends NotificationsState {
  final ApiErrorModel error;
  const NotificationsError(this.error);
}
