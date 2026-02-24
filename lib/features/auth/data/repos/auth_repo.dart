import '../../../../core/networking/api_error_handler.dart';
import '../../../../core/networking/api_result.dart';
import '../../../../core/networking/api_services.dart';
import '../models/send_otp_request.dart';
import '../models/send_otp_response.dart';


class AuthRepo {
  final ApiServices _apiServices;

  const AuthRepo(this._apiServices);

  // ── Register ───────────────────────────────────────────────────────────────

  Future<ApiResult<SendOtpResponse>> sendOtp(String email) async {
    try {
      final response =
          await _apiServices.sendOtp(SendOtpRequest(email: email));
      return Success(response);
    } catch (e) {
      return Failure(ApiErrorHandler.handle(e));
    }
  }

    /// Verify OTP code
  // Future<ApiResult<VerifyOtpResponse>> verifyOtp({
  //   required String email,
  //   required String otp,
  // }) async {
  //   try {
  //     final response = await _apiServices.verifyOtp(
  //       VerifyOtpRequest(email: email, otp: otp),
  //     );
  //     return ApiResult.success(response);
  //   } catch (error) {
  //     return ApiResult.failure(ApiErrorHandler.handle(error));
  //   }
  // }



  // Future<ApiResult<RegisterResponse>> register(RegisterRequest request) async {
  //   try {
  //     final response = await _apiServices.register(request);
  //     return Success(response);
  //   } catch (e) {
  //     return Failure(ApiErrorHandler.handle(e));
  //   }
  // }

  // // ── Login ──────────────────────────────────────────────────────────────────

  // Future<ApiResult<LoginResponse>> login(LoginRequest request) async {
  //   try {
  //     final response = await _apiServices.login(request);
  //     return Success(response);
  //   } catch (e) {
  //     return Failure(ApiErrorHandler.handle(e));
  //   }
  // }

  // // ── Forgot Password ────────────────────────────────────────────────────────

  // Future<ApiResult<ForgotPasswordResponse>> forgotPassword(
  //     String email) async {
  //   try {
  //     final response = await _apiServices
  //         .forgotPassword(ForgotPasswordRequest(email: email));
  //     return Success(response);
  //   } catch (e) {
  //     return Failure(ApiErrorHandler.handle(e));
  //   }
  // }

  // Future<ApiResult<ResetPasswordResponse>> resetPassword(
  //     ResetPasswordRequest request) async {
  //   try {
  //     final response = await _apiServices.resetPassword(request);
  //     return Success(response);
  //   } catch (e) {
  //     return Failure(ApiErrorHandler.handle(e));
  //   }
  // }
}