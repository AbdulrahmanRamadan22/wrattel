import 'package:wrattel/features/packages/data/models/user_packages_response.dart';

import '../../../../core/networking/api_error_handler.dart';
import '../../../../core/networking/api_result.dart';
import '../../../../core/networking/api_services.dart';
import '../models/available_sessions_response.dart';
import '../models/join_session_response.dart';
import '../models/leave_session_response.dart';
import '../models/ads_response.dart';
import '../models/tracks_response.dart';
import '../../../teacher/data/models/start_call_response.dart';
import '../../../teacher/data/models/end_call_response.dart';

class HomeRepo {
  final ApiServices _apiServices;

  const HomeRepo(this._apiServices);

  Future<ApiResult<AvailableSessionsResponse>> getAvailableSessions() async {
    try {
      final response = await _apiServices.getAvailableSessions();
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<JoinSessionResponse>> joinSession(int id) async {
    try {
      final response = await _apiServices.joinSession(id);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<LeaveSessionResponse>> leaveSession(int id) async {
    try {
      final response = await _apiServices.leaveSession(id);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<AdsResponse>> getAds(int page, int perPage) async {
    try {
      final response = await _apiServices.getAds(page, perPage);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<TracksResponse>> getTracks(int page, int perPage) async {
    try {
      final response = await _apiServices.getTracks(page, perPage);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<UserPackagesResponse>> getUserPackages(int page, int perPage) async {
    try {
      final response = await _apiServices.getUserPackages(page, perPage);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<StartCallResponse>> startCall(int teacherId) async {
    try {
      final response = await _apiServices.startCall(teacherId);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<EndCallResponse>> endCall(int callId) async {
    try {
      final response = await _apiServices.endCall(callId);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }
}
