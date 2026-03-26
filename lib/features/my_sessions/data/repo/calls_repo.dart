import '../../../../../core/networking/api_error_handler.dart';
import '../../../../../core/networking/api_result.dart';
import '../../../../../core/networking/api_services.dart';
import '../models/calls_response.dart';

class CallsRepo {
  final ApiServices _apiServices;

  const CallsRepo(this._apiServices);

  Future<ApiResult<CallsResponse>> getCalls(int page) async {
    try {
      final response = await _apiServices.getCalls(page);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }
}
