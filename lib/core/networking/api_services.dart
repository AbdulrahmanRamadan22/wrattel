import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:wrattel/features/auth/data/models/verify_otp_request.dart';
import 'package:wrattel/features/auth/data/models/verify_otp_response.dart';

import '../../features/auth/data/models/complete_register_request.dart';
import '../../features/auth/data/models/complete_register_response.dart';
import '../../features/auth/data/models/countries_response.dart';
import '../../features/auth/data/models/send_otp_request.dart';
import '../../features/auth/data/models/send_otp_response.dart';
import 'api_constants.dart';

part 'api_services.g.dart';

@RestApi(baseUrl: ApiConstant.apiBaseUrl)
abstract class ApiServices {
  factory ApiServices(Dio dio, {String baseUrl}) = _ApiServices;

  // ── Auth ───────────────────────────────────────────────────────────────────

  /// Send OTP to email for registration verification
  @POST(ApiConstant.sendOtp)
  Future<SendOtpResponse> sendOtp(@Body() SendOtpRequest request);

  /// Verify OTP code for registration
  @POST(ApiConstant.verifyOtp)
  Future<VerifyOtpResponse> verifyOtp(@Body() VerifyOtpRequest request);

  /// Get list of countries with pagination
  @GET(ApiConstant.countries)
  Future<CountriesResponse> getCountries(
    @Query('page') int? page,
    @Query('per_page') int? perPage,
  );

  /// Complete registration with multipart/form-data
 /// Complete registration
@POST(ApiConstant.completeRegister)
@MultiPart()
Future<CompleteRegisterResponse> completeRegister(@Body() FormData formData);
}
