import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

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
  Future<SendOtpResponse> sendOtp(
    @Body() SendOtpRequest request,
  );
}