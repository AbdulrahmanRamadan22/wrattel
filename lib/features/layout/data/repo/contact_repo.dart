import '../../../../core/networking/api_error_handler.dart';
import '../../../../core/networking/api_result.dart';
import '../../../../core/networking/api_services.dart';
import '../models/contact_settings_response.dart';

class ContactRepo {
  final ApiServices _apiServices;

  const ContactRepo(this._apiServices);

  Future<ApiResult<ContactSettingsResponse>> getContactSettings() async {
    try {
      final response = await _apiServices.getContactSettings();
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }
}
