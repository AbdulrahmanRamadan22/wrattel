import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/config/env_config.dart';
import 'package:wrattel/core/networking/api_error_model.dart';
import 'package:wrattel/core/networking/api_result.dart';
import 'package:wrattel/core/networking/pusher_service.dart';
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

  TeacherCubit(this._teacherRepo, this._pusherService, this._homeCubit) : super(TeacherInitial()) {
    _favoriteIds = _teacherRepo.getLocalFavoriteIds();
  }

  bool isLoaded = false;

  void initPusher(int userId) {
    _pusherService.initPusher(
      apiKey: EnvConfig.pusherKey, 
      cluster: EnvConfig.pusherCluster,
      onEvent: (channel, event, data) {
        if (event == EnvConfig.pusherTeacherStatusEvent) {
           try {
             final teacherId = data['teacherId'] as int?;
             final isOnline = data['isOnline'] as bool?;
             if (teacherId != null && isOnline != null) {
               updateOnlineStatus(teacherId, isOnline);
             }
           } catch (e) {
             debugPrint("Error parsing Pusher status event: $e");
           }
        } else if (event == 'notification.received') {
          try {
            final notificationData = data['notification'];
            if (notificationData != null) {
              final notification = NotificationModel.fromJson(notificationData);
              getIt<NotificationsCubit>().addNewNotification(notification);
            }
          } catch (e) {
            debugPrint("Error parsing Pusher notification event: $e");
          }
        }
      }
    );
    _pusherService.subscribeToChannel(EnvConfig.pusherTeacherStatusChannel);
    if (userId != 0) {
      _pusherService.subscribeToChannel('private-App.Models.User.$userId');
    }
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

  void updateOnlineStatus(int teacherId, bool isOnline) {
    // Update in master list
    final index = _allTeachersMaster.indexWhere((t) => t.id == teacherId);
    if (index != -1) {
      final t = _allTeachersMaster[index];
      _allTeachersMaster[index] = TeacherModelPublic(
        id: t.id,
        applicationId: t.applicationId,
        name: t.name,
        photoUrl: t.photoUrl,
        isOnline: isOnline,
        qualification: t.qualification,
        country: t.country,
        languages: t.languages,
        specialties: t.specialties,
        experienceYears: t.experienceYears,
        about: t.about,
      );
      _homeCubit.updateTeacherStatus(teacherId, isOnline);
      _applyLocalFilters();
    }
  }

  Future<void> getTeacherProfile(int id) async {
    emit(GetTeacherProfileLoading());
    final result = await _teacherRepo.getTeacherProfile(id);
    switch (result) {
      case Success(data: final response):
        if (response.data != null) {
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
