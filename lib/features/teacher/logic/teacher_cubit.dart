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
  const TeacherSuccess({required this.teachers, this.pagination});
}

class TeacherError extends TeacherState {
  final ApiErrorModel errorHandler;
  const TeacherError({required this.errorHandler});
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

  void initPusher(int userId) {
    if (_isPusherInitialized) {
      if (userId != 0 && _currentSubscribedUserId != userId) {
        _currentSubscribedUserId = userId;
        _pusherService.subscribeToChannel('private-App.Models.User.$userId');
        _pusherService.subscribeToChannel('private-student.$userId');
        _pusherService.subscribeToChannel('user.$userId');
        _pusherService.subscribeToChannel('student.$userId');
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
    _pusherService.subscribeToChannel(EnvConfig.pusherTeacherStatusChannel);
    // Group channels from backend spec
    _pusherService.subscribeToChannel('private-group.students');
    
    if (userId != 0) {
      _pusherService.subscribeToChannel('private-App.Models.User.$userId');
      _pusherService.subscribeToChannel('private-student.$userId');
      _pusherService.subscribeToChannel('user.$userId');
      _pusherService.subscribeToChannel('student.$userId');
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

  final List<TeacherModelPublic> _allTeachersMaster = [];
  List<TeacherModelPublic> get allTeachers => _allTeachersMaster;
  List<int> _favoriteIds = [];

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
    _applyLocalFilters();
  }

  Future<void> getTeachers({bool isRefresh = false}) async {
    if (isRefresh || _allTeachersMaster.isEmpty) {
      emit(TeacherLoading());
      
      // Fetch a large number to handle local filtering
      final result = await _teacherRepo.getTeachers(
        page: 1,
        perPage: 100, 
      );

      _favoriteIds = _teacherRepo.getLocalFavoriteIds();

      switch (result) {
        case Success(data: final response):
          isLoaded = true;
          _allTeachersMaster.clear();
          _allTeachersMaster.addAll(response.data?.teachers ?? []);
          _applyLocalFilters();
        case Failure(error: final error):
          emit(TeacherError(errorHandler: error));
      }
    } else {
      _applyLocalFilters();
    }
  }

  Future<void> getTrackTeachers(int trackId, {String? trackName}) async {
    emit(TeacherLoading());
    final result = await _teacherRepo.getTrackTeachers(trackId);

    switch (result) {
      case Success(data: final response):
        isLoaded = true;
        _allTeachersMaster.clear();
        
        final rawTeachers = response.data?.teachers ?? [];
        final filteredTeachers = rawTeachers.where((t) {
          final teacherSpecialties = t.specialties ?? [];
          if (teacherSpecialties.isEmpty) return false;
          return teacherSpecialties.any((specialty) {
            bool idMatch = specialty.id == trackId;
            bool nameMatch = trackName != null && 
                (specialty.name?.toLowerCase().contains(trackName.toLowerCase()) == true ||
                 trackName.toLowerCase().contains(specialty.name?.toLowerCase() ?? ''));
            return idMatch || nameMatch;
          });
        }).toList();

        _allTeachersMaster.addAll(filteredTeachers);
        emit(TeacherSuccess(
          teachers: _allTeachersMaster,
          pagination: response.data?.pagination,
        ));
      case Failure(error: final error):
        emit(TeacherError(errorHandler: error));
    }
  }

  void _applyLocalFilters() {
    var filteredList = List<TeacherModelPublic>.from(_allTeachersMaster);

    // 1. Filter by Name (Search)
    if (currentName != null && currentName!.isNotEmpty) {
      filteredList = filteredList.where((t) => 
        (t.name?.toLowerCase() ?? '').contains(currentName!.toLowerCase())
      ).toList();
    }

    // 2. Filter by Nationality
    if (currentNationality != null && currentNationality != 'الكل') {
      filteredList = filteredList.where((t) => t.country == currentNationality).toList();
    }

    // 3. Filter by Language
    if (currentLanguage != null && currentLanguage != 'الكل') {
      filteredList = filteredList.where((t) => 
        (t.languages ?? []).any((l) => l.toLowerCase() == currentLanguage!.toLowerCase())
      ).toList();
    }

    // 4. Filter by Status (Online/Offline)
    if (currentStatus != null && currentStatus != 'الكل') {
      final bool wantOnline = currentStatus == 'متصل الآن' || currentStatus == 'online';
      filteredList = filteredList.where((t) => (t.isOnline ?? false) == wantOnline).toList();
    }

    // 5. Filter by Riwaya
    if (currentRiwaya != null && currentRiwaya != 'الكل') {
      // Assuming riwaya might be in specialties or another field if available
      // For now, matching specialty name as a placeholder if riwaya isn't a direct field
      filteredList = filteredList.where((t) => 
        (t.specialties ?? []).any((s) => s.name?.contains(currentRiwaya!) ?? false)
      ).toList();
    }

    // 6. Filter by Specialty ID
    if (currentSpecialtyId != null) {
      filteredList = filteredList.where((t) =>
        (t.specialties ?? []).any((s) => s.id == currentSpecialtyId)
      ).toList();
    }

    // 7. Filter by Rating
    if (currentRating != null && currentRating! > 0) {
      // Assuming rating exists in model, otherwise ignore
    }

    // 8. Filter by Student Track — only show teachers who teach the student's track.
    // A teacher qualifies if their specialties list contains a track
    // whose name matches (case-insensitive) the student's enrolled track.
    if (currentStudentTrack != null && currentStudentTrack!.isNotEmpty) {
      final studentTrackLower = currentStudentTrack!.toLowerCase();
      filteredList = filteredList.where((t) {
        final teacherSpecialties = t.specialties ?? [];
        if (teacherSpecialties.isEmpty) return false;
        return teacherSpecialties.any(
          (specialty) => (specialty.name?.toLowerCase() ?? '').contains(studentTrackLower) ||
                     studentTrackLower.contains(specialty.name?.toLowerCase() ?? ''),
        );
      }).toList();
    }

    emit(TeacherSuccess(
      teachers: filteredList,
      pagination: null,
    ));
  }

  Future<void> toggleFavorite(int teacherId) async {
    // Optimistic Update
    await _teacherRepo.toggleLocalFavorite(teacherId);
    _favoriteIds = _teacherRepo.getLocalFavoriteIds();
    
    _applyLocalFilters();

    // API Sync
    final result = await _teacherRepo.toggleFavorite(teacherId);
    
    if (result is Failure) {
      await _teacherRepo.toggleLocalFavorite(teacherId); // Toggle back
      _favoriteIds = _teacherRepo.getLocalFavoriteIds();
      _applyLocalFilters();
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
    if (name != null) currentName = name.trim().isEmpty ? null : name;
    if (nationality != null) currentNationality = nationality;
    if (language != null) currentLanguage = language;
    if (status != null) currentStatus = status;
    if (riwaya != null) currentRiwaya = riwaya;
    if (specialtyId != null) currentSpecialtyId = specialtyId;
    if (rating != null) currentRating = rating;

    _applyLocalFilters();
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
    _applyLocalFilters();
  }

  TeacherModelPublic? _currentTeacherProfile;
  TeacherModelPublic? get currentTeacherProfile => _currentTeacherProfile;

  void clearCurrentTeacherProfile() {
    _currentTeacherProfile = null;
    if (_allTeachersMaster.isNotEmpty) {
      _applyLocalFilters();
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

    // 1. Update in master list
    final index = _allTeachersMaster.indexWhere((t) => _matchesTeacherId(t, teacherId));
    if (index != -1) {
      _allTeachersMaster[index] = _allTeachersMaster[index].copyWith(isOnline: isOnline);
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
      _applyLocalFilters();
    }
  }

  Future<void> getTeacherProfile(int id) async {
    emit(GetTeacherProfileLoading());
    final result = await _teacherRepo.getTeacherProfile(id);
    switch (result) {
      case Success(data: final response):
        if (response.data != null) {
          _currentTeacherProfile = response.data;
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
