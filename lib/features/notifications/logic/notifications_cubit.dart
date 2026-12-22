import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/networking/api_result.dart';
import '../data/models/notifications_response.dart';
import '../data/repo/notifications_repo.dart';
import 'notifications_state.dart';
import '../../../../core/cache/shared_pref.dart';
import '../../../../core/cache/shared_pref_keys.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  final NotificationsRepo _notificationsRepo;

  NotificationsCubit(this._notificationsRepo) : super(const NotificationsInitial());

  List<NotificationModel> allNotifications = [];
  int currentPage = 1;
  bool isFetchingMore = false;
  int unreadCount = 0;

  Future<void> getNotifications({bool isRefresh = false}) async {
    if (isRefresh) {
      currentPage = 1;
      allNotifications.clear();
      emit(const NotificationsLoading());
    } else if (state is! NotificationsSuccess) {
      emit(const NotificationsLoading());
    }

    final result = await _notificationsRepo.getNotifications(currentPage);

    switch (result) {
      case Success(data: final response):
        final newNotifications = response.data?.notifications?.data ?? [];
        unreadCount = response.data?.unreadCount ?? 0;
        
        if (isRefresh) {
          allNotifications = newNotifications;
        } else {
          allNotifications.addAll(newNotifications);
        }

        final hasMore = response.data?.notifications?.hasMore ??
            (response.data?.notifications?.nextPageUrl != null);
        emit(NotificationsSuccess(
          List.from(allNotifications),
          hasMore: hasMore,
          unreadCount: unreadCount,
        ));

        if (hasMore) {
          currentPage++;
        }
      case Failure(error: final error):
        emit(NotificationsError(error));
    }
  }

  Future<void> loadMore() async {
    if (isFetchingMore || state is! NotificationsSuccess) return;

    final currentState = state as NotificationsSuccess;
    if (!currentState.hasMore) return;

    isFetchingMore = true;
    final result = await _notificationsRepo.getNotifications(currentPage);

    switch (result) {
      case Success(data: final response):
        final newNotifications = response.data?.notifications?.data ?? [];
        allNotifications.addAll(newNotifications);
        
        final hasMore = response.data?.notifications?.hasMore ??
            (response.data?.notifications?.nextPageUrl != null);
        emit(NotificationsSuccess(
          List.from(allNotifications),
          hasMore: hasMore,
          unreadCount: unreadCount,
        ));

        if (hasMore) {
          currentPage++;
        }
      case Failure():
        // Silently fail for load more
        break;
    }
    isFetchingMore = false;
  }

  Future<void> markAsRead(String notificationId) async {
    final result = await _notificationsRepo.markAsRead(notificationId);
    if (result is Success) {
      final index = allNotifications.indexWhere((n) => n.id == notificationId);
      bool decremented = false;
      if (index != -1) {
        final current = allNotifications[index];
        final wasUnread = !(current.isRead ?? false);
        allNotifications[index] = NotificationModel(
          id: current.id,
          title: current.title,
          message: current.message,
          type: current.type,
          channelId: current.channelId,
          targetId: current.targetId,
          actionUrl: current.actionUrl,
          imageUrl: current.imageUrl,
          payload: current.payload,
          isRead: true,
          createdAt: current.createdAt,
          date: current.date,
          time: current.time,
        );
        decremented = wasUnread;
      } else {
        decremented = unreadCount > 0;
      }

      final serverUnread =
          (result as Success<MarkAsReadResponse>).data.data?.unreadCount;
      unreadCount = serverUnread ??
          (decremented ? (unreadCount - 1).clamp(0, 9999) : unreadCount);

      emit(NotificationsSuccess(
        List.from(allNotifications),
        hasMore: state is NotificationsSuccess
            ? (state as NotificationsSuccess).hasMore
            : false,
        unreadCount: unreadCount,
      ));
    }
  }

  Future<void> markAllAsRead() async {
    final result = await _notificationsRepo.markAllAsRead();
    if (result is Success) {
      // Update all local notifications to is_read = true
      for (int i = 0; i < allNotifications.length; i++) {
        final n = allNotifications[i];
        allNotifications[i] = NotificationModel(
          id: n.id,
          title: n.title,
          message: n.message,
          type: n.type,
          channelId: n.channelId,
          targetId: n.targetId,
          actionUrl: n.actionUrl,
          imageUrl: n.imageUrl,
          payload: n.payload,
          isRead: true,
          createdAt: n.createdAt,
          date: n.date,
          time: n.time,
        );
      }
      unreadCount =
          (result as Success<MarkAsReadResponse>).data.data?.unreadCount ?? 0;
      emit(NotificationsSuccess(
        List.from(allNotifications),
        hasMore: state is NotificationsSuccess
            ? (state as NotificationsSuccess).hasMore
            : false,
        unreadCount: unreadCount,
      ));
    }
  }

  Future<({bool success, String message})> deleteNotification(
      String notificationId) async {
    final index = allNotifications.indexWhere((n) => n.id == notificationId);
    if (index == -1) {
      return (success: false, message: 'الإشعار غير موجود');
    }

    final removedNotification = allNotifications[index];
    final bool wasUnread = !(removedNotification.isRead ?? false);

    // Optimistically remove from list
    allNotifications.removeAt(index);
    if (wasUnread && unreadCount > 0) {
      unreadCount--;
    }
    emit(NotificationsSuccess(
      List.from(allNotifications),
      hasMore: state is NotificationsSuccess
          ? (state as NotificationsSuccess).hasMore
          : false,
      unreadCount: unreadCount,
    ));

    final result = await _notificationsRepo.deleteNotification(notificationId);
    switch (result) {
      case Success(data: final response):
        if (response.data?.unreadCount != null) {
          unreadCount = response.data!.unreadCount!;
          emit(NotificationsSuccess(
            List.from(allNotifications),
            hasMore: state is NotificationsSuccess
                ? (state as NotificationsSuccess).hasMore
                : false,
            unreadCount: unreadCount,
          ));
        }
        return (
          success: true,
          message: response.message ?? 'تم حذف الإشعار بنجاح.',
        );

      case Failure(error: final error):
        // Rollback on failure
        allNotifications.insert(index, removedNotification);
        if (wasUnread) {
          unreadCount++;
        }
        emit(NotificationsSuccess(
          List.from(allNotifications),
          hasMore: state is NotificationsSuccess
              ? (state as NotificationsSuccess).hasMore
              : false,
          unreadCount: unreadCount,
        ));
        return (
          success: false,
          message: error.message ?? 'فشل حذف الإشعار، يرجى المحاولة لاحقاً',
        );
    }
  }

  Future<({bool success, String message})> deleteAllNotifications() async {
    if (allNotifications.isEmpty) {
      return (success: false, message: 'لا توجد إشعارات لحذفها');
    }

    final backupNotifications = List<NotificationModel>.from(allNotifications);
    final backupUnreadCount = unreadCount;

    allNotifications.clear();
    unreadCount = 0;
    emit(const NotificationsSuccess(
      [],
      hasMore: false,
      unreadCount: 0,
    ));

    final result = await _notificationsRepo.deleteAllNotifications();
    switch (result) {
      case Success(data: final response):
        return (
          success: true,
          message: response.message ?? 'تم حذف جميع الإشعارات بنجاح.',
        );

      case Failure(error: final error):
        // Rollback
        allNotifications = backupNotifications;
        unreadCount = backupUnreadCount;
        emit(NotificationsSuccess(
          List.from(allNotifications),
          hasMore: false,
          unreadCount: unreadCount,
        ));
        return (
          success: false,
          message: error.message ?? 'فشل حذف الإشعارات، يرجى المحاولة لاحقاً',
        );
    }
  }

  // Method to handle real-time notification from Pusher / FCM
  void addNewNotification(NotificationModel notification) {
    final bool isEnabled = SharedPrefHelper.getData(key: SharedPrefKeys.notificationsEnabled) ?? true;
    if (!isEnabled) return;

    if (notification.id != null &&
        notification.id!.isNotEmpty &&
        allNotifications.any((n) => n.id == notification.id)) {
      return;
    }

    allNotifications.insert(0, notification);
    unreadCount++;
    
    if (state is NotificationsSuccess) {
      final currentState = state as NotificationsSuccess;
      emit(NotificationsSuccess(
        List.from(allNotifications),
        hasMore: currentState.hasMore,
        unreadCount: unreadCount,
      ));
    } else {
      // If not in success state yet, just make sure unreadCount is updated for when it loads
      emit(NotificationsSuccess(
        List.from(allNotifications),
        hasMore: false,
        unreadCount: unreadCount,
      ));
    }
  }
}
