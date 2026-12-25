import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_callkit_incoming/flutter_callkit_incoming.dart';
import 'package:flutter_callkit_incoming/entities/entities.dart';
import 'package:wrattel/core/config/env_config.dart';
import 'package:wrattel/core/helpers/local_notification_service.dart';
import 'package:wrattel/core/networking/api_error_model.dart';
import 'package:wrattel/core/networking/api_result.dart';
import 'package:wrattel/core/networking/pusher_service.dart';
import 'package:wrattel/core/services/call_keepalive_service.dart';
import 'package:wrattel/features/notifications/logic/notifications_cubit.dart';
import 'package:wrattel/features/notifications/data/models/notifications_response.dart';
import 'package:wrattel/features/home/logic/home_cubit.dart';
import 'package:wrattel/features/teacher/data/models/teachers_response.dart';
import 'package:wrattel/features/teacher/data/repo/teacher_repo.dart';

import '../../../core/di/dependency_injection.dart';

abstract class TeacherState {
  const TeacherState();
}

class TeacherInitial extends TeacherState {}

class TeacherLoading extends TeacherState {}
class TeacherPaginationLoading extends TeacherState {}

class TeacherSuccess extends TeacherState {
  final List<TeacherModelPublic> teachers;
  final Pagination? pagination;
  final bool hasMore;
  final bool isLoadingMore;
  final List<TeacherModelPublic> onlineTeachers;
  final bool onlineHasMore;
  final bool isLoadingMoreOnline;
  final List<TeacherModelPublic> favoriteTeachers;
  final bool favoritesHasMore;
  final bool isLoadingMoreFavorites;
  const TeacherSuccess({
    required this.teachers,
    this.pagination,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.onlineTeachers = const [],
    this.onlineHasMore = false,
    this.isLoadingMoreOnline = false,
    this.favoriteTeachers = const [],
    this.favoritesHasMore = false,
    this.isLoadingMoreFavorites = false,
  });
}

class TeacherError extends TeacherState {
  final ApiErrorModel errorHandler;
  const TeacherError({required this.errorHandler});
}

class TeacherRefreshFailure extends TeacherState {
  final ApiErrorModel errorHandler;
  const TeacherRefreshFailure({required this.errorHandler});
}

class GetTeacherProfileLoading extends TeacherState {}

class GetTeacherProfileSuccess extends TeacherState {
  final TeacherModelPublic teacher;
  const GetTeacherProfileSuccess({required this.teacher});
}

class GetTeacherProfileFailure extends TeacherState {
  final ApiErrorModel errorHandler;
  const GetTeacherProfileFailure({required this.errorHandler});
}

class GetTrackTeachersLoading extends TeacherState {}

class GetTrackTeachersSuccess extends TeacherState {
  final List<TeacherModelPublic> teachers;
  final bool hasMore;
  final bool isLoadingMore;
  const GetTrackTeachersSuccess({
    required this.teachers,
    this.hasMore = false,
    this.isLoadingMore = false,
  });
}

class GetTrackTeachersError extends TeacherState {
  final ApiErrorModel errorHandler;
  const GetTrackTeachersError({required this.errorHandler});
}

class _TeachersTabBucket {
  final List<TeacherModelPublic> teachers = [];
  int currentPage = 1;
  int totalPages = 1;
  bool hasMore = false;
  bool isLoadingMore = false;
  bool isLoaded = false;
  Pagination? lastPagination;
  int requestId = 0;

  void updatePagination(Pagination? pagination, int fetchedCount) {
    lastPagination = pagination;
    if (fetchedCount == 0 || pagination == null) {
      hasMore = false;
      return;
    }
    currentPage = pagination.currentPage ?? currentPage;
    totalPages = pagination.totalPages ?? currentPage;
    hasMore = (pagination.nextPageUrl != null &&
            pagination.nextPageUrl!.trim().isNotEmpty) ||
        (currentPage < totalPages);
  }
}

class TeacherCubit extends Cubit<TeacherState> {
  final TeacherRepo _teacherRepo;
  final PusherService _pusherService;
  final HomeCubit _homeCubit;

  /// كول باك يُستدعى عند إنهاء أو إلغاء أو رفض المكالمة من طرف المعلم/الخادم
  void Function(int callId, String status)? onCallEndedByPeer;

  TeacherCubit(this._teacherRepo, this._pusherService, this._homeCubit) : super(TeacherInitial()) {
    _favoriteIds = _teacherRepo.getLocalFavoriteIds();
  }

  bool isLoaded = false;
  bool _isPusherInitialized = false;
  int? _currentSubscribedUserId;
  bool _isTeachersStatusSubscribed = false;

  void enterTeachersScreen() {
    if (_isTeachersStatusSubscribed) return;
    _isTeachersStatusSubscribed = true;
    _pusherService.subscribeToChannel(EnvConfig.pusherTeacherStatusChannel);
  }

  void leaveTeachersScreen() {
    if (!_isTeachersStatusSubscribed) return;
    _isTeachersStatusSubscribed = false;
    _pusherService.unsubscribeFromChannel(EnvConfig.pusherTeacherStatusChannel);
  }

  void initPusher(int userId) {
    if (_isPusherInitialized) {
      if (userId != 0 && _currentSubscribedUserId != userId) {
        final previousId = _currentSubscribedUserId;
        if (previousId != null && previousId != 0) {
          _pusherService.unsubscribeFromChannel(
            'private-App.Models.User.$previousId',
          );
          _pusherService.unsubscribeFromChannel('private-student.$previousId');
        }
        _currentSubscribedUserId = userId;
        _pusherService.subscribeToChannel('private-App.Models.User.$userId');
        _pusherService.subscribeToChannel('private-student.$userId');
      }
      return;
    }

    _isPusherInitialized = true;
    _currentSubscribedUserId = userId != 0 ? userId : null;

    _pusherService.initPusher(
      apiKey: EnvConfig.pusherKey,
      cluster: EnvConfig.pusherCluster,
      // ── Called once when WebSocket handshake succeeds ──────────────────
      onConnected: () {
        // Start the Android foreground service to keep the WS alive
        // in background / Doze Mode
        CallKeepaliveService.start();
      },
      onEvent: (channel, event, data) {
        debugPrint('📡 Pusher raw event [$channel] -> $event : $data');

        // ── 1. Teacher online-status update ─────────────────────────────
        if (event == EnvConfig.pusherTeacherStatusEvent ||
            event == '.${EnvConfig.pusherTeacherStatusEvent}' ||
            event == 'status.changed' ||
            event == 'teacher.status' ||
            event == 'TeacherStatusChanged') {
          try {
            dynamic parsedData = data;
            if (data is String) {
              try {
                parsedData = jsonDecode(data);
              } catch (_) {}
            }

            if (parsedData is Map) {
              final rawId = parsedData['teacher_id'] ??
                  parsedData['teacherId'] ??
                  parsedData['id'] ??
                  parsedData['user_id'];
              final teacherId = rawId != null ? int.tryParse(rawId.toString()) : null;

              final rawOnline = parsedData['is_online'] ??
                  parsedData['isOnline'] ??
                  parsedData['online'] ??
                  parsedData['status'];

              bool? isOnline;
              if (rawOnline is bool) {
                isOnline = rawOnline;
              } else if (rawOnline != null) {
                final str = rawOnline.toString().toLowerCase();
                isOnline = str == '1' || str == 'true' || str == 'online';
              }

              if (teacherId != null && isOnline != null) {
                updateOnlineStatus(teacherId, isOnline);
              }
            }
          } catch (e) {
            debugPrint('Error parsing Pusher status event: $e');
          }

        // ── 2. Admin Broadcast (admin_broadcast) ─────────────────────────
        } else if (event == 'AdminBroadcast' || event == 'AdminBroadcastEvent' || event == 'admin.broadcast') {
          try {
            final title = (data is Map && data['title'] != null)
                ? data['title'].toString()
                : 'تنبيه إداري';
            final message = (data is Map && data['message'] != null)
                ? data['message'].toString()
                : (data is Map && data['body'] != null ? data['body'].toString() : '');
            final id = (data is Map && data['id'] != null)
                ? data['id'].toString()
                : DateTime.now().millisecondsSinceEpoch.toString();

            final notification = NotificationModel(
              id: id,
              title: title,
              message: message,
              type: 'admin_broadcast',
              actionUrl: (data is Map ? data['action_url'] : null)?.toString(),
              imageUrl: (data is Map
                      ? (data['image_url'] ?? data['image'])
                      : null)
                  ?.toString(),
              payload: data is Map ? Map<String, dynamic>.from(data) : null,
              isRead: false,
              createdAt: 'الآن',
            );

            // 1. Add to in-memory list + increment unread badge
            getIt<NotificationsCubit>().addNewNotification(notification);

            // 2. Show system status-bar banner
            LocalNotificationService.showNotification(
              id: id.hashCode,
              title: title,
              body: message,
              payload: jsonEncode(notification.toDeepLinkData()),
              channelId: LocalNotificationService.channelGeneral,
              type: 'admin_broadcast',
              imageUrl: notification.imageUrl,
              deduplicationId: id,
            );
          } catch (e) {
            debugPrint('Error parsing AdminBroadcast event: $e');
          }

        // ── 3. Dynamic User Notification ────────────────────────────────
        } else if (event == 'Illuminate\\Notifications\\Events\\BroadcastNotificationCreated' ||
                   event == 'notification.received' ||
                   event == 'DynamicNotification') {
          try {
            final notificationMap = (data is Map && data['notification'] != null)
                ? data['notification']
                : data;
            if (notificationMap is Map) {
              final title = notificationMap['title']?.toString() ?? 'ورتل';
              final message = notificationMap['body']?.toString() ??
                  notificationMap['message']?.toString() ?? '';
              final id = notificationMap['id']?.toString() ??
                  DateTime.now().millisecondsSinceEpoch.toString();

              final notification = NotificationModel.fromJson(
                Map<String, dynamic>.from(notificationMap),
              );

              // 1. Add to in-memory list + increment unread badge
              getIt<NotificationsCubit>().addNewNotification(notification);

              // 2. Show system status-bar banner
              LocalNotificationService.showNotification(
                id: id.hashCode,
                title: title,
                body: message,
                payload: jsonEncode(notification.toDeepLinkData()),
                channelId: notification.channelId,
                type: notification.type,
                imageUrl: notification.imageUrl,
                deduplicationId: id,
              );
            }
          } catch (e) {
            debugPrint('Error parsing Pusher notification event: $e');
          }

        // ── 4. Incoming Private Call ────────────────────────────────────
        } else if (event == 'incoming.call' || event == 'IncomingPrivateCall' || event == 'call') {
          try {
            debugPrint('📞 Incoming call event detected via Pusher: $data');
            final callId = (data is Map && data['call_id'] != null)
                ? data['call_id'].toString()
                : 'call_${DateTime.now().millisecondsSinceEpoch}';
            final callerName = (data is Map && data['caller_name'] != null)
                ? data['caller_name'].toString()
                : 'مكالمة واردة';
            final avatar = (data is Map && data['avatar'] != null)
                ? data['avatar'].toString()
                : null;

            final params = CallKitParams(
              id: callId,
              nameCaller: callerName,
              appName: 'ورتل',
              avatar: avatar,
              type: 0,
              duration: 30000,
              android: const AndroidParams(
                isCustomNotification: true,
                isShowLogo: false,
                ringtonePath: 'system_ringtone_default',
                backgroundColor: '#024F57',
                actionColor: '#4CAF50',
                textAccept: 'قبول',
                textDecline: 'رفض',
              ),
              ios: const IOSParams(
                iconName: 'CallKitLogo',
                handleType: 'generic',
                supportsVideo: false,
                maximumCallsPerCallGroup: 1,
              ),
              extra: data is Map<String, dynamic> ? data : null,
            );

            FlutterCallkitIncoming.showCallkitIncoming(params);
          } catch (e) {
            debugPrint('Error handling incoming call: $e');
          }

        // ── 5. Call Ended / Cancelled / Rejected by peer ───────────────
        } else if (_isCallEndedOrRejectedEvent(event)) {
          dynamic parsedData = data;
          if (data is String) {
            try {
              parsedData = jsonDecode(data);
            } catch (_) {}
          }
          final status = (parsedData is Map && parsedData['status'] != null)
              ? parsedData['status'].toString().toLowerCase().trim()
              : '';
          if (status.isEmpty ||
              status == 'rejected' ||
              status == 'ended' ||
              status == 'declined' ||
              status == 'cancelled') {
            FlutterCallkitIncoming.endAllCalls();
            int callId = 0;
            if (parsedData is Map) {
              final rawCallId = parsedData['call_id'] ??
                  parsedData['callId'] ??
                  parsedData['id'] ??
                  parsedData['session_id'] ??
                  parsedData['sessionId'] ??
                  (parsedData['call'] is Map ? parsedData['call']['id'] : null);
              callId = int.tryParse(rawCallId?.toString() ?? '0') ?? 0;
            }
            debugPrint('📞 TeacherCubit: Received call ended/rejected event ($event, status=$status) with callId=$callId');
            onCallEndedByPeer?.call(callId, status);
          }
        }
      },
    );
    // Group channels from backend spec (teachers-status is subscribed only while on TeachersScreen)
    _pusherService.subscribeToChannel('private-group.students');

    if (userId != 0) {
      _pusherService.subscribeToChannel('private-App.Models.User.$userId');
      _pusherService.subscribeToChannel('private-student.$userId');
    }
  }

  bool _isCallEndedOrRejectedEvent(String eventName) {
    final clean = eventName
        .toLowerCase()
        .replaceAll('.', '')
        .replaceAll('_', '')
        .replaceAll('-', '')
        .replaceAll('\\', '')
        .replaceAll('/', '');
    return clean.contains('reject') ||
           clean.contains('cancel') ||
           clean.contains('decline') ||
           clean.contains('callend') ||
           clean.contains('sessionend') ||
           clean.contains('callstatusupdated') ||
           clean.contains('timeout') ||
           clean == 'end' ||
           clean.endsWith('callrejected') ||
           clean.endsWith('callended') ||
           clean.endsWith('callcancelled');
  }

  final _TeachersTabBucket _allTab = _TeachersTabBucket();
  final _TeachersTabBucket _onlineTab = _TeachersTabBucket();

  List<TeacherModelPublic> get allTeachers => _allTab.teachers;
  List<TeacherModelPublic> get filteredTeachers => _allTab.teachers;
  List<TeacherModelPublic> get onlineTeachers => _onlineTab.teachers;
  final List<TeacherModelPublic> _favoriteTeachers = [];
  List<TeacherModelPublic> get favoriteTeachers => _favoriteTeachers;
  List<int> _favoriteIds = [];
  int _favoritesRequestId = 0;

  static const int _teachersPerPage = 15;
  int _activeTabIndex = 0;

  int _favoritesCurrentPage = 1;
  int _favoritesTotalPages = 1;
  bool _favoritesHasMore = false;
  bool _isLoadingMoreFavorites = false;
  bool _favoritesLoaded = false;

  bool get hasMore => _allTab.hasMore;
  bool get isLoadingMore => _allTab.isLoadingMore;
  bool get onlineHasMore => _onlineTab.hasMore;
  bool get isLoadingMoreOnline => _onlineTab.isLoadingMore;
  bool get favoritesHasMore => _favoritesHasMore;
  bool get isLoadingMoreFavorites => _isLoadingMoreFavorites;

  // Filter values
  String? currentName;
  String? currentNationality;
  String? currentLanguage;
  String? currentStatus;
  String? currentRiwaya;
  int? currentSpecialtyId;
  double? currentRating;

  /// The track the current student is enrolled in (used to filter teachers).
  /// When set, only teachers who teach this track will be shown.
  String? currentStudentTrack;

  /// Call this once after loading the student profile to restrict teacher list
  /// to only those who specialise in the student's enrolled track.
  void setStudentTrack(String? trackName) {
    currentStudentTrack = trackName;
    if (_allTab.isLoaded || _onlineTab.isLoaded) {
      _emitSuccess();
    }
  }

  String? get _effectiveAllStatus {
    if (currentStatus == null || currentStatus == 'الكل') return null;
    if (currentStatus == 'متصل الآن' || currentStatus == 'متصل') return 'online';
    if (currentStatus == 'غير متصل') return 'offline';
    return currentStatus;
  }

  void setActiveTab(int index) {
    if (_activeTabIndex == index) return;
    _activeTabIndex = index;

    if (index == 0) {
      if (!_allTab.isLoaded) {
        getTeachers(isRefresh: true, showLoading: true);
      }
    } else if (index == 1) {
      if (!_onlineTab.isLoaded) {
        getOnlineTeachers(isRefresh: true, showLoading: true);
      }
    } else if (index == 2) {
      if (!_favoritesLoaded) {
        getFavorites(isRefresh: true, showLoading: true);
      }
    }
  }

  Future<void> getTeachers({
    bool isRefresh = false,
    bool showLoading = false,
  }) =>
      _fetchBucket(
        bucket: _allTab,
        status: _effectiveAllStatus,
        isRefresh: isRefresh,
        showLoading: showLoading,
      );

  Future<void> getOnlineTeachers({
    bool isRefresh = false,
    bool showLoading = false,
  }) =>
      _fetchBucket(
        bucket: _onlineTab,
        status: 'online',
        isRefresh: isRefresh,
        showLoading: showLoading,
      );

  Future<void> _fetchBucket({
    required _TeachersTabBucket bucket,
    required String? status,
    required bool isRefresh,
    required bool showLoading,
  }) async {
    if (!isRefresh && bucket.isLoaded && bucket.teachers.isNotEmpty) {
      _emitSuccess();
      return;
    }

    final int requestId = ++bucket.requestId;
    bucket.isLoadingMore = false;
    final bool shouldEmitLoading =
        bucket.teachers.isEmpty || state is TeacherError || showLoading;
    if (shouldEmitLoading && !isClosed) {
      emit(TeacherLoading());
    }

    final result = await _teacherRepo.getTeachers(
      page: 1,
      perPage: _teachersPerPage,
      name: currentName,
      nationality: currentNationality == 'الكل' ? null : currentNationality,
      language: currentLanguage == 'الكل' ? null : currentLanguage,
      status: status,
      riwaya: currentRiwaya == 'الكل' ? null : currentRiwaya,
      specialtyId: currentSpecialtyId,
      rating: (currentRating != null && currentRating! > 0)
          ? currentRating
          : null,
    );

    if (isClosed || requestId != bucket.requestId) return;

    _favoriteIds = _teacherRepo.getLocalFavoriteIds();

    switch (result) {
      case Success(data: final response):
        isLoaded = true;
        bucket.isLoaded = true;
        final teachers = response.data?.teachers ?? [];
        bucket.currentPage = 1;
        bucket.updatePagination(response.data?.pagination, teachers.length);
        bucket.teachers
          ..clear()
          ..addAll(teachers);
        await _syncFavoritesFromTeachers(teachers);
        _emitSuccess();
      case Failure(error: final error):
        if (bucket.teachers.isEmpty && _allTab.teachers.isEmpty) {
          emit(TeacherError(errorHandler: error));
        } else {
          emit(TeacherRefreshFailure(errorHandler: error));
          _emitSuccess();
        }
    }
  }

  Future<void> loadMoreTeachers() =>
      _loadMoreBucket(bucket: _allTab, status: _effectiveAllStatus);

  Future<void> loadMoreOnlineTeachers() =>
      _loadMoreBucket(bucket: _onlineTab, status: 'online');

  Future<void> _loadMoreBucket({
    required _TeachersTabBucket bucket,
    required String? status,
  }) async {
    if (bucket.isLoadingMore || !bucket.hasMore || isClosed) return;

    final int requestId = bucket.requestId;
    bucket.isLoadingMore = true;
    _emitSuccess();

    final result = await _teacherRepo.getTeachers(
      page: bucket.currentPage + 1,
      perPage: _teachersPerPage,
      name: currentName,
      nationality: currentNationality == 'الكل' ? null : currentNationality,
      language: currentLanguage == 'الكل' ? null : currentLanguage,
      status: status,
      riwaya: currentRiwaya == 'الكل' ? null : currentRiwaya,
      specialtyId: currentSpecialtyId,
      rating: (currentRating != null && currentRating! > 0)
          ? currentRating
          : null,
    );

    if (isClosed || requestId != bucket.requestId) return;
    bucket.isLoadingMore = false;

    switch (result) {
      case Success(data: final response):
        final newTeachers = response.data?.teachers ?? [];
        bucket.updatePagination(response.data?.pagination, newTeachers.length);
        final existingIds = bucket.teachers.map((t) => t.id).toSet();
        for (final teacher in newTeachers) {
          if (teacher.id == null || !existingIds.contains(teacher.id)) {
            bucket.teachers.add(teacher);
            if (teacher.id != null) existingIds.add(teacher.id);
          }
        }
        await _syncFavoritesFromTeachers(newTeachers);
        _emitSuccess();
      case Failure(error: final error):
        emit(TeacherRefreshFailure(errorHandler: error));
        _emitSuccess();
    }
  }

  Future<void> getFavorites({
    bool isRefresh = false,
    bool showLoading = false,
  }) async {
    if (!isRefresh && _favoritesLoaded) {
      _emitSuccess();
      return;
    }

    final int requestId = ++_favoritesRequestId;
    _isLoadingMoreFavorites = false;
    if (showLoading && !isClosed) {
      emit(TeacherLoading());
    }

    final result = await _teacherRepo.getFavorites(
      page: 1,
      perPage: _teachersPerPage,
    );

    if (isClosed || requestId != _favoritesRequestId) return;

    switch (result) {
      case Success(data: final response):
        _favoritesLoaded = true;
        final data = response.data;
        _favoritesCurrentPage = data.currentPage;
        _favoritesTotalPages = data.lastPage;
        _favoritesHasMore =
            data.data.isNotEmpty && _favoritesCurrentPage < _favoritesTotalPages;

        _favoriteTeachers
          ..clear()
          ..addAll(data.data.map(_mapFavoriteToTeacher));

        final syncedIds = _favoriteTeachers
            .map((t) => t.id)
            .whereType<int>()
            .toSet()
            .toList();
        _favoriteIds = syncedIds;
        await _teacherRepo.saveLocalFavoriteIds(syncedIds);

        _emitSuccess();
      case Failure(error: final error):
        if (_favoriteTeachers.isEmpty && _allTab.teachers.isEmpty) {
          emit(TeacherError(errorHandler: error));
        } else {
          emit(TeacherRefreshFailure(errorHandler: error));
          _emitSuccess();
        }
    }
  }

  Future<void> loadMoreFavorites() async {
    if (_isLoadingMoreFavorites || !_favoritesHasMore || isClosed) return;

    final int requestId = _favoritesRequestId;
    _isLoadingMoreFavorites = true;
    _emitSuccess();

    final result = await _teacherRepo.getFavorites(
      page: _favoritesCurrentPage + 1,
      perPage: _teachersPerPage,
    );

    if (isClosed || requestId != _favoritesRequestId) return;
    _isLoadingMoreFavorites = false;

    switch (result) {
      case Success(data: final response):
        final data = response.data;
        _favoritesCurrentPage = data.currentPage;
        _favoritesTotalPages = data.lastPage;
        _favoritesHasMore =
            data.data.isNotEmpty && _favoritesCurrentPage < _favoritesTotalPages;

        final existingIds = _favoriteTeachers.map((t) => t.id).toSet();
        for (final fav in data.data) {
          if (!existingIds.contains(fav.id)) {
            _favoriteTeachers.add(_mapFavoriteToTeacher(fav));
            existingIds.add(fav.id);
          }
          if (!_favoriteIds.contains(fav.id)) {
            _favoriteIds.add(fav.id);
          }
        }
        await _teacherRepo.saveLocalFavoriteIds(_favoriteIds);
        _emitSuccess();
      case Failure(error: final error):
        emit(TeacherRefreshFailure(errorHandler: error));
        _emitSuccess();
    }
  }

  TeacherModelPublic _mapFavoriteToTeacher(dynamic fav) {
    final existing =
        _allTab.teachers.where((t) => t.id == fav.id).firstOrNull ??
            _onlineTab.teachers.where((t) => t.id == fav.id).firstOrNull;
    if (existing != null) {
      return existing.copyWith(
        photoUrl: (fav.photoUrl as String?) ?? existing.photoUrl,
        isOnline: (fav.isOnline as bool?) ?? existing.isOnline,
        rating: (fav.rating as num?) ?? existing.rating,
        reviewsCount: (fav.reviewsCount as int?) ?? existing.reviewsCount,
        isFavorite: (fav.isFavorite as bool?) ?? true,
      );
    }

    return TeacherModelPublic(
      id: fav.id as int,
      name: fav.name as String?,
      photoUrl: fav.photoUrl as String?,
      qualification: fav.qualification as String?,
      country: fav.country as String?,
      experienceYears: fav.experienceYears as int?,
      isOnline: fav.isOnline as bool?,
      rating: fav.rating as num?,
      reviewsCount: fav.reviewsCount as int?,
      isFavorite: (fav.isFavorite as bool?) ?? true,
    );
  }

  Future<void> _syncFavoritesFromTeachers(
    List<TeacherModelPublic> teachers,
  ) async {
    bool changed = false;
    final favSet = _favoriteIds.toSet();
    for (final teacher in teachers) {
      final id = teacher.id;
      final isFav = teacher.isFavorite;
      if (id == null || isFav == null) continue;
      if (isFav && !favSet.contains(id)) {
        favSet.add(id);
        changed = true;
      } else if (!isFav && favSet.contains(id)) {
        favSet.remove(id);
        changed = true;
      }
    }
    if (changed) {
      _favoriteIds = favSet.toList();
      await _teacherRepo.saveLocalFavoriteIds(_favoriteIds);
    }
  }

  final _TeachersTabBucket _trackTab = _TeachersTabBucket();
  List<TeacherModelPublic> get trackTeachers => _trackTab.teachers;
  bool get trackHasMore => _trackTab.hasMore;
  bool get isLoadingMoreTrack => _trackTab.isLoadingMore;

  int? _currentTrackId;
  String? trackSearch;
  String? trackNationality;
  String? trackLanguage;
  String? trackStatus;
  String? trackRiwaya;
  double? trackRating;

  String? get _effectiveTrackStatus {
    if (trackStatus == null || trackStatus == 'الكل') return null;
    if (trackStatus == 'متصل الآن' || trackStatus == 'متصل') return 'online';
    if (trackStatus == 'غير متصل') return 'offline';
    return trackStatus;
  }

  void _setTeacherFavoriteInCaches(int teacherId, bool isFav) {
    final allIdx = _allTab.teachers.indexWhere((t) => t.id == teacherId);
    if (allIdx != -1) {
      _allTab.teachers[allIdx] =
          _allTab.teachers[allIdx].copyWith(isFavorite: isFav);
    }
    final onlineIdx = _onlineTab.teachers.indexWhere((t) => t.id == teacherId);
    if (onlineIdx != -1) {
      _onlineTab.teachers[onlineIdx] =
          _onlineTab.teachers[onlineIdx].copyWith(isFavorite: isFav);
    }
    final trackIdx = _trackTab.teachers.indexWhere((t) => t.id == teacherId);
    if (trackIdx != -1) {
      _trackTab.teachers[trackIdx] =
          _trackTab.teachers[trackIdx].copyWith(isFavorite: isFav);
    }
    if (_currentTeacherProfile?.id == teacherId) {
      _currentTeacherProfile =
          _currentTeacherProfile!.copyWith(isFavorite: isFav);
    }
  }

  void _emitTrackSuccess() {
    if (isClosed) return;
    emit(GetTrackTeachersSuccess(
      teachers: List<TeacherModelPublic>.unmodifiable(_trackTab.teachers),
      hasMore: _trackTab.hasMore,
      isLoadingMore: _trackTab.isLoadingMore,
    ));
  }

  Future<void> getTrackTeachers(
    int trackId, {
    String? trackName,
    bool isRefresh = true,
    bool showLoading = true,
  }) async {
    if (_currentTrackId != trackId) {
      _currentTrackId = trackId;
      trackSearch = null;
      trackNationality = null;
      trackLanguage = null;
      trackStatus = null;
      trackRiwaya = null;
      trackRating = null;
      _trackTab.teachers.clear();
      _trackTab.hasMore = false;
      _trackTab.isLoaded = false;
    }

    if (!isRefresh && _trackTab.isLoaded && _trackTab.teachers.isNotEmpty) {
      _emitTrackSuccess();
      return;
    }

    final int requestId = ++_trackTab.requestId;
    _trackTab.isLoadingMore = false;
    if (showLoading || _trackTab.teachers.isEmpty) {
      emit(GetTrackTeachersLoading());
    }

    final result = await _teacherRepo.getTrackTeachers(
      trackId: trackId,
      page: 1,
      perPage: _teachersPerPage,
      name: trackSearch,
      nationality: trackNationality == 'الكل' ? null : trackNationality,
      language: trackLanguage == 'الكل' ? null : trackLanguage,
      status: _effectiveTrackStatus,
      riwaya: trackRiwaya == 'الكل' ? null : trackRiwaya,
      rating: (trackRating != null && trackRating! > 0) ? trackRating : null,
    );

    if (isClosed || requestId != _trackTab.requestId) return;

    _favoriteIds = _teacherRepo.getLocalFavoriteIds();

    switch (result) {
      case Success(data: final response):
        _trackTab.isLoaded = true;
        final teachers = response.data?.teachers ?? [];
        _trackTab.currentPage = 1;
        _trackTab.updatePagination(response.data?.pagination, teachers.length);
        _trackTab.teachers
          ..clear()
          ..addAll(teachers);
        await _syncFavoritesFromTeachers(teachers);
        _emitTrackSuccess();
      case Failure(error: final error):
        if (_trackTab.teachers.isEmpty) {
          emit(GetTrackTeachersError(errorHandler: error));
        } else {
          _emitTrackSuccess();
        }
    }
  }

  Future<void> loadMoreTrackTeachers() async {
    final trackId = _currentTrackId;
    if (trackId == null || _trackTab.isLoadingMore || !_trackTab.hasMore) {
      return;
    }

    final int requestId = _trackTab.requestId;
    final int nextPage = _trackTab.currentPage + 1;
    _trackTab.isLoadingMore = true;
    _emitTrackSuccess();

    final result = await _teacherRepo.getTrackTeachers(
      trackId: trackId,
      page: nextPage,
      perPage: _teachersPerPage,
      name: trackSearch,
      nationality: trackNationality == 'الكل' ? null : trackNationality,
      language: trackLanguage == 'الكل' ? null : trackLanguage,
      status: _effectiveTrackStatus,
      riwaya: trackRiwaya == 'الكل' ? null : trackRiwaya,
      rating: (trackRating != null && trackRating! > 0) ? trackRating : null,
    );

    if (isClosed || requestId != _trackTab.requestId) return;

    _trackTab.isLoadingMore = false;
    switch (result) {
      case Success(data: final response):
        final newTeachers = response.data?.teachers ?? [];
        final existingIds = _trackTab.teachers.map((t) => t.id).toSet();
        final uniqueNew =
            newTeachers.where((t) => !existingIds.contains(t.id)).toList();
        _trackTab.teachers.addAll(uniqueNew);
        _trackTab.currentPage = nextPage;
        _trackTab.updatePagination(
          response.data?.pagination,
          newTeachers.length,
        );
        await _syncFavoritesFromTeachers(uniqueNew);
        _emitTrackSuccess();
      case Failure():
        _emitTrackSuccess();
    }
  }

  void updateTrackFilters({
    String? name,
    String? nationality,
    String? language,
    String? status,
    String? riwaya,
    double? rating,
  }) {
    final trackId = _currentTrackId;
    if (trackId == null) return;

    if (name != null) trackSearch = name.trim().isEmpty ? null : name.trim();
    if (nationality != null) trackNationality = nationality;
    if (language != null) trackLanguage = language;
    if (status != null) trackStatus = status;
    if (riwaya != null) trackRiwaya = riwaya;
    if (rating != null) {
      trackRating = rating <= 0 ? null : rating;
    }

    getTrackTeachers(trackId, isRefresh: true, showLoading: true);
  }

  void clearTrackFilters() {
    final trackId = _currentTrackId;
    trackSearch = null;
    trackNationality = null;
    trackLanguage = null;
    trackStatus = null;
    trackRiwaya = null;
    trackRating = null;
    if (trackId != null) {
      getTrackTeachers(trackId, isRefresh: true, showLoading: true);
    }
  }

  void _emitSuccess() {
    var filteredFavorites = List<TeacherModelPublic>.from(_favoriteTeachers);
    if (currentName != null && currentName!.isNotEmpty) {
      final q = currentName!.toLowerCase();
      filteredFavorites = filteredFavorites
          .where((t) => (t.name?.toLowerCase() ?? '').contains(q))
          .toList();
    }

    emit(TeacherSuccess(
      teachers: List<TeacherModelPublic>.from(_allTab.teachers),
      pagination: _allTab.lastPagination,
      hasMore: _allTab.hasMore,
      isLoadingMore: _allTab.isLoadingMore,
      onlineTeachers: _onlineTab.teachers
          .where((t) => t.isOnline ?? false)
          .toList(),
      onlineHasMore: _onlineTab.hasMore,
      isLoadingMoreOnline: _onlineTab.isLoadingMore,
      favoriteTeachers: filteredFavorites,
      favoritesHasMore: _favoritesHasMore,
      isLoadingMoreFavorites: _isLoadingMoreFavorites,
    ));
  }

  Future<void> toggleFavorite(int teacherId) async {
    final wasFavorite = _favoriteIds.contains(teacherId);
    final nextFavorite = !wasFavorite;

    // Optimistic Update
    await _teacherRepo.toggleLocalFavorite(teacherId);
    _favoriteIds = _teacherRepo.getLocalFavoriteIds();
    _setTeacherFavoriteInCaches(teacherId, nextFavorite);

    if (wasFavorite) {
      _favoriteTeachers.removeWhere((t) => t.id == teacherId);
    } else {
      final match =
          _allTab.teachers.where((t) => t.id == teacherId).firstOrNull ??
              _onlineTab.teachers.where((t) => t.id == teacherId).firstOrNull ??
              (_currentTeacherProfile?.id == teacherId
                  ? _currentTeacherProfile
                  : null);
      if (match != null && !_favoriteTeachers.any((t) => t.id == teacherId)) {
        _favoriteTeachers.insert(0, match.copyWith(isFavorite: true));
      }
    }

    _emitSuccess();

    // API Sync
    final result = await _teacherRepo.toggleFavorite(teacherId);

    if (result is Failure) {
      await _teacherRepo.toggleLocalFavorite(teacherId); // Toggle back
      _favoriteIds = _teacherRepo.getLocalFavoriteIds();
      _setTeacherFavoriteInCaches(teacherId, wasFavorite);
      _favoritesLoaded = false;
      _emitSuccess();
    } else {
      _favoritesLoaded = false;
    }
  }

  bool isFavorite(int teacherId) {
    return _favoriteIds.contains(teacherId);
  }

  void updateFilters({
    String? name,
    String? nationality,
    String? language,
    String? status,
    String? riwaya,
    int? specialtyId,
    double? rating,
  }) {
    if (name != null) currentName = name.trim().isEmpty ? null : name.trim();
    if (nationality != null) currentNationality = nationality;
    if (language != null) currentLanguage = language;
    if (status != null) currentStatus = status;
    if (riwaya != null) currentRiwaya = riwaya;
    if (specialtyId != null) currentSpecialtyId = specialtyId;
    if (rating != null) {
      currentRating = rating <= 0 ? null : rating;
    }

    _allTab.isLoaded = false;
    _onlineTab.isLoaded = false;

    if (_activeTabIndex == 1) {
      getOnlineTeachers(isRefresh: true, showLoading: true);
    } else if (_activeTabIndex == 2) {
      _emitSuccess();
    } else {
      getTeachers(isRefresh: true, showLoading: true);
    }
  }

  void clearFilters() {
    currentName = null;
    currentNationality = null;
    currentLanguage = null;
    currentStatus = null;
    currentRiwaya = null;
    currentSpecialtyId = null;
    currentRating = null;
    // Note: we do NOT reset currentStudentTrack here — it is always enforced.
    _allTab.isLoaded = false;
    _onlineTab.isLoaded = false;

    if (_activeTabIndex == 1) {
      getOnlineTeachers(isRefresh: true, showLoading: true);
    } else if (_activeTabIndex == 2) {
      _emitSuccess();
    } else {
      getTeachers(isRefresh: true, showLoading: true);
    }
  }

  TeacherModelPublic? _currentTeacherProfile;
  TeacherModelPublic? get currentTeacherProfile => _currentTeacherProfile;

  void clearCurrentTeacherProfile() {
    _currentTeacherProfile = null;
    if (_allTab.isLoaded || _onlineTab.isLoaded) {
      _emitSuccess();
    }
  }

  bool _matchesTeacherId(TeacherModelPublic teacher, int targetId) {
    return teacher.id == targetId ||
        teacher.userData?.id == targetId ||
        teacher.profileData?.userId == targetId ||
        teacher.applicationId == targetId;
  }

  void updateOnlineStatus(int teacherId, bool isOnline) {
    debugPrint('📡 TeacherCubit: Received online status update for teacher ID: $teacherId -> isOnline: $isOnline');

    // 1. Update in cached lists
    final index =
        _allTab.teachers.indexWhere((t) => _matchesTeacherId(t, teacherId));
    if (index != -1) {
      _allTab.teachers[index] =
          _allTab.teachers[index].copyWith(isOnline: isOnline);
    }
    final onlineIndex =
        _onlineTab.teachers.indexWhere((t) => _matchesTeacherId(t, teacherId));
    if (onlineIndex != -1) {
      _onlineTab.teachers[onlineIndex] =
          _onlineTab.teachers[onlineIndex].copyWith(isOnline: isOnline);
    } else if (isOnline && index != -1) {
      _onlineTab.teachers.insert(0, _allTab.teachers[index]);
    }
    final favIndex =
        _favoriteTeachers.indexWhere((t) => _matchesTeacherId(t, teacherId));
    if (favIndex != -1) {
      _favoriteTeachers[favIndex] =
          _favoriteTeachers[favIndex].copyWith(isOnline: isOnline);
    }
    final trackIndex =
        _trackTab.teachers.indexWhere((t) => _matchesTeacherId(t, teacherId));
    if (trackIndex != -1) {
      _trackTab.teachers[trackIndex] =
          _trackTab.teachers[trackIndex].copyWith(isOnline: isOnline);
    }

    // 2. Notify HomeCubit
    _homeCubit.updateTeacherStatus(teacherId, isOnline);

    // 3. Handle currently viewed teacher profile
    final currentProfile = _currentTeacherProfile ??
        (state is GetTeacherProfileSuccess
            ? (state as GetTeacherProfileSuccess).teacher
            : null);

    final isMatchingCurrentProfile =
        currentProfile != null && _matchesTeacherId(currentProfile, teacherId);

    if (isMatchingCurrentProfile) {
      _currentTeacherProfile = currentProfile.copyWith(isOnline: isOnline);
      debugPrint('📡 TeacherCubit: Emitting updated GetTeacherProfileSuccess for teacher ID: $teacherId (isOnline: $isOnline)');
      emit(GetTeacherProfileSuccess(teacher: _currentTeacherProfile!));
    } else if (state is GetTeacherProfileSuccess || _currentTeacherProfile != null) {
      debugPrint('📡 TeacherCubit: Currently on profile view; kept profile state intact');
    } else {
      _emitSuccess();
    }
  }

  Future<void> getTeacherProfile(int id) async {
    emit(GetTeacherProfileLoading());
    final result = await _teacherRepo.getTeacherProfile(id);
    switch (result) {
      case Success(data: final response):
        if (response.data != null) {
          _currentTeacherProfile = response.data;
          await _syncFavoritesFromTeachers([response.data!]);
          emit(GetTeacherProfileSuccess(teacher: response.data!));
        } else {
          emit(GetTeacherProfileFailure(
              errorHandler: ApiErrorModel(message: 'Profile data is null')));
        }
      case Failure(error: final error):
        emit(GetTeacherProfileFailure(errorHandler: error));
    }
  }

  @override
  Future<void> close() {
    // We don't disconnect pusher here as it might be used by other cubits
    // unless we are sure it's the only one.
    return super.close();
  }
}
