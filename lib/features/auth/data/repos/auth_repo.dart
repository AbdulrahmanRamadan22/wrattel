import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:wrattel/features/auth/data/models/verify_otp_response.dart';

import '../../../../core/networking/api_error_handler.dart';
import '../../../../core/networking/api_result.dart';
import '../../../../core/networking/api_services.dart';
import '../models/complete_register_request.dart';
import '../models/complete_register_response.dart';
import '../models/countries_response.dart';
import '../models/send_otp_request.dart';
import '../models/send_otp_response.dart';
import '../models/verify_otp_request.dart';

class AuthRepo {
  final ApiServices _apiServices;

  const AuthRepo(this._apiServices);

  // ── Register ───────────────────────────────────────────────────────────────

  Future<ApiResult<SendOtpResponse>> sendOtp(String email) async {
    try {
      final response = await _apiServices.sendOtp(SendOtpRequest(email: email));
      return Success(response);
    } catch (e) {
      return Failure(ApiErrorHandler.handle(e));
    }
  }

  /// Verify OTP code sent to email
  Future<ApiResult<VerifyOtpResponse>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await _apiServices.verifyOtp(
        VerifyOtpRequest(email: email, otp: otp),
      );
      return Success(response);
    } catch (e) {
      return Failure(ApiErrorHandler.handle(e));
    }
  }

  /// Get all countries (loads all pages automatically)
  Future<ApiResult<List<CountryModel>>> getCountries() async {
    try {
      final List<CountryModel> allCountries = [];
      int currentPage = 1;
      bool hasMore = true;

      while (hasMore) {
        final response = await _apiServices.getCountries(
          currentPage,
          250, // per_page كبير عشان نجيب الكل في أقل requests
        );
        allCountries.addAll(response.data.data);
        hasMore = response.data.nextPageUrl != null;
        currentPage++;
      }

      return Success(allCountries);
    } catch (e) {
      return Failure(ApiErrorHandler.handle(e));
    }
  }

  /// Complete registration with full profile data
  Future<ApiResult<CompleteRegisterResponse>> completeRegister(
    CompleteRegisterRequest request,
  ) async {
    try {
      final formData = await request.toFormData();
      final response = await _apiServices.completeRegister(formData);
      return Success(response);
    } catch (e) {
      // ✅ أضف السطرين دول مؤقتاً
      debugPrint('❌ completeRegister ERROR TYPE: ${e.runtimeType}');
      debugPrint('❌ completeRegister ERROR: $e');
      if (e is DioException) {
        debugPrint('❌ DioException type: ${e.type}');
        debugPrint('❌ DioException response: ${e.response?.data}');
        debugPrint('❌ DioException status: ${e.response?.statusCode}');
      }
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
