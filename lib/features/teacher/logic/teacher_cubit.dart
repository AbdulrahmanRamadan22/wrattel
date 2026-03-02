import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/networking/api_error_model.dart';
import 'package:wrattel/core/networking/api_result.dart';
import 'package:wrattel/core/networking/pusher_service.dart';
import 'package:wrattel/features/teacher/data/models/teachers_response.dart';
import 'package:wrattel/features/teacher/data/repo/teacher_repo.dart';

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

class TeacherCubit extends Cubit<TeacherState> {
  final TeacherRepo _teacherRepo;
  final PusherService _pusherService;

  TeacherCubit(this._teacherRepo, this._pusherService) : super(TeacherInitial()) {
    _favoriteIds = _teacherRepo.getLocalFavoriteIds();
  }

  bool isLoaded = false;

  void initPusher() {
    _pusherService.initPusher(
      apiKey: 'YOUR_PUSHER_KEY', 
      cluster: 'YOUR_CLUSTER',
      onEvent: (channel, event, data) {
        if (event == 'teacher-status-updated') {
           // Parse data and call updateOnlineStatus
        }
      }
    );
    _pusherService.subscribeToChannel('teachers-status');
  }

  final List<TeacherModelPublic> _allTeachersMaster = [];
  List<int> _favoriteIds = [];

  // Filter values
  String? currentName;
  String? currentNationality;
  String? currentLanguage;
  String? currentStatus;
  String? currentRiwaya;
  int? currentSpecialtyId;
  double? currentRating;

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

    emit(TeacherSuccess(
      teachers: filteredList,
      pagination: null, // Pagination is handled locally now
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
      _applyLocalFilters();
    }
  }

  @override
  Future<void> close() {
    _pusherService.disconnect();
    return super.close();
  }
}
