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

        final hasMore = response.data?.notifications?.nextPageUrl != null;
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
        
        final hasMore = response.data?.notifications?.nextPageUrl != null;
        emit(NotificationsSuccess(
          List.from(allNotifications),
          hasMore: hasMore,
          unreadCount: unreadCount,
        ));

        if (hasMore) {
          currentPage++;
        }
      case Failure(error: final error):
        // Silently fail for load more
        break;
    }
    isFetchingMore = false;
  }

  Future<void> markAsRead(String notificationId) async {
    final result = await _notificationsRepo.markAsRead(notificationId);
    if (result is Success) {
      // Update local state without full refresh
      final index = allNotifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        final updated = NotificationModel(
          id: allNotifications[index].id,
          title: allNotifications[index].title,
          message: allNotifications[index].message,
          type: allNotifications[index].type,
          payload: allNotifications[index].payload,
          isRead: true,
          createdAt: allNotifications[index].createdAt,
          date: allNotifications[index].date,
          time: allNotifications[index].time,
        );
        allNotifications[index] = updated;
        unreadCount = (result as Success<MarkAsReadResponse>).data.data?.unreadCount ?? (unreadCount - 1).clamp(0, 999);
        emit(NotificationsSuccess(
          List.from(allNotifications),
          hasMore: state is NotificationsSuccess ? (state as NotificationsSuccess).hasMore : false,
          unreadCount: unreadCount,
        ));
      }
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
          payload: n.payload,
          isRead: true,
          createdAt: n.createdAt,
          date: n.date,
          time: n.time,
        );
      }
      unreadCount = 0;
      emit(NotificationsSuccess(
        List.from(allNotifications),
        hasMore: state is NotificationsSuccess ? (state as NotificationsSuccess).hasMore : false,
        unreadCount: 0,
      ));
    }
  }

  // Method to handle real-time notification from Pusher
  void addNewNotification(NotificationModel notification) {
    final bool isEnabled = SharedPrefHelper.getData(key: SharedPrefKeys.notificationsEnabled) ?? true;
    if (!isEnabled) return;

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
