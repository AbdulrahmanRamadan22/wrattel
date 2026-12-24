import '../../../../../core/networking/api_error_handler.dart';
import '../../../../../core/networking/api_result.dart';
import '../../../../../core/networking/api_services.dart';
import '../models/sessions_log_response.dart';

class CallsRepo {
  final ApiServices _apiServices;

  const CallsRepo(this._apiServices);

  Future<ApiResult<SessionsLogResponse>> getSessionsLog({
    required String type,
    required int page,
    int perPage = 15,
  }) async {
    try {
      final response = await _apiServices.getSessionsLog(type, page, perPage);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }
}
