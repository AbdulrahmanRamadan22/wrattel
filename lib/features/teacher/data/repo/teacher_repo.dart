import 'package:wrattel/core/cache/shared_pref.dart';
import 'package:wrattel/core/cache/shared_pref_keys.dart';
import 'package:wrattel/core/networking/api_error_handler.dart';
import 'package:wrattel/core/networking/api_result.dart';
import 'package:wrattel/core/networking/api_services.dart';
import 'package:wrattel/features/teacher/data/models/favorites_response.dart';
import 'package:wrattel/features/teacher/data/models/teachers_response.dart';
import 'package:wrattel/features/teacher/data/models/teacher_profile_response.dart';
import 'package:wrattel/features/teacher/data/models/rate_teacher_request.dart';
import 'package:wrattel/features/teacher/data/models/rate_teacher_response.dart';

class TeacherRepo {
  final ApiServices _apiServices;

  TeacherRepo(this._apiServices);

  Future<ApiResult<TeachersResponse>> getTeachers({
    required int page,
    int perPage = 10,
    String? name,
    String? nationality,
    String? language,
    String? status,
    String? riwaya,
    int? specialtyId,
    double? rating,
  }) async {
    try {
      final response = await _apiServices.getTeachers(
        page,
        perPage,
        name,
        nationality,
        language,
        status,
        riwaya,
        specialtyId,
        rating,
      );
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<TeachersResponse>> getTrackTeachers({
    required int trackId,
    int page = 1,
    int perPage = 15,
    String? name,
    String? nationality,
    String? language,
    String? status,
    String? riwaya,
    double? rating,
  }) async {
    try {
      final response = await _apiServices.getTrackTeachers(
        trackId,
        page,
        perPage,
        name,
        nationality,
        language,
        status,
        riwaya,
        rating,
      );
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<TeacherProfileResponse>> getTeacherProfile(int teacherId) async {
    try {
      final response = await _apiServices.getTeacherProfile(teacherId);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  // ── Favorites ─────────────────────────────────────────────────────────────

  Future<ApiResult<FavoritesResponse>> getFavorites({
    required int page,
    int perPage = 10,
  }) async {
    try {
      final response = await _apiServices.getFavorites(page, perPage);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<FavoriteToggleResponse>> toggleFavorite(int teacherId) async {
    try {
      final response = await _apiServices.toggleFavorite(teacherId);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<RateTeacherResponse>> rateTeacher(RateTeacherRequest request) async {
    try {
      final response = await _apiServices.rateTeacher(request);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  // ── Local Storage Management ──────────────────────────────────────────────

  List<int> getLocalFavoriteIds() {
    final idsStr = SharedPrefHelper.getData(key: SharedPrefKeys.favoriteTeacherIds) as String?;
    if (idsStr == null || idsStr.isEmpty) return [];
    return idsStr.split(',').map((e) => int.parse(e)).toList();
  }

  Future<void> saveLocalFavoriteIds(List<int> ids) async {
    final idsStr = ids.join(',');
    await SharedPrefHelper.saveData(key: SharedPrefKeys.favoriteTeacherIds, value: idsStr);
  }

  Future<void> toggleLocalFavorite(int teacherId) async {
    final ids = getLocalFavoriteIds();
    if (ids.contains(teacherId)) {
      ids.remove(teacherId);
    } else {
      ids.add(teacherId);
    }
    await saveLocalFavoriteIds(ids);
  }
}
