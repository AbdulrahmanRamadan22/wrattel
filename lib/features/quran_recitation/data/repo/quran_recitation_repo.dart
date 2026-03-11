import 'package:wrattel/features/home/data/models/join_session_response.dart';
import 'package:wrattel/features/home/data/models/leave_session_response.dart';

import '../../../../core/networking/api_error_handler.dart';
import '../../../../core/networking/api_result.dart';
import '../../../../core/networking/api_services.dart';
import '../../../home/data/models/available_sessions_response.dart';
import '../models/session_history_response.dart';

class QuranRecitationRepo {
  final ApiServices _apiServices;

  const QuranRecitationRepo(this._apiServices);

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

  Future<ApiResult<SessionHistoryResponse>> getSessionHistory(int page) async {
    try {
      final response = await _apiServices.getSessionHistory(page);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }
}
