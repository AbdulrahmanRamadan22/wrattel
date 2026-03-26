import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:wrattel/features/auth/data/models/change_password_request.dart';
import 'package:wrattel/features/auth/data/models/change_password_response.dart';
import 'package:wrattel/features/auth/data/models/forgot_password_request.dart';
import 'package:wrattel/features/auth/data/models/verify_otp_response.dart';

import '../../../../core/networking/api_constants.dart';
import '../../../../core/networking/api_error_handler.dart';
import '../../../../core/networking/api_result.dart';
import '../../../../core/networking/api_services.dart';
import '../../../../core/cache/shared_pref.dart';
import '../../../../core/cache/shared_pref_keys.dart';
import '../models/complete_register_request.dart';
import '../models/complete_register_response.dart';
import '../models/countries_response.dart';
import '../models/forgot_password_response.dart';
import '../models/login_request.dart';
import '../models/login_response.dart';
import '../models/reset_password_request.dart';
import '../models/reset_password_response.dart';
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

  // ── Login ──────────────────────────────────────────────────────────────────

  Future<ApiResult<LoginResponse>> login(LoginRequest request) async {
    try {
      final response = await _apiServices.login(request);
      return Success(response);
    } catch (e) {
      return Failure(ApiErrorHandler.handle(e));
    }
  }

  // ── Forgot Password ────────────────────────────────────────────────

  Future<ApiResult<ForgotPasswordResponse>> forgotPassword(String email) async {
    try {
      final response = await _apiServices
          .forgotPassword(ForgotPasswordRequest(email: email));
      return Success(response);
    } catch (e) {
      return Failure(ApiErrorHandler.handle(e));
    }
  }

  Future<ApiResult<VerifyOtpResponse>> checkForgotPasswordOtp({
    required String email,
    required String otp,
  }) async {
    try {
      final response = await _apiServices.checkForgotPasswordOtp(
        VerifyOtpRequest(email: email, otp: otp),
      );
      return Success(response);
    } catch (e) {
      return Failure(ApiErrorHandler.handle(e));
    }
  }

  Future<ApiResult<ResetPasswordResponse>> resetPassword(
      ResetPasswordRequest request) async {
    try {
      final response = await _apiServices.resetPassword(request);
      return Success(response);
    } catch (e) {
      return Failure(ApiErrorHandler.handle(e));
    }
  }

  // ── Session Management ──────────────────────────────────────────────────

  Future<void> saveUserSession({
    required String token,
    required String name,
    required String photo,
    required String gender,
    required int userId,
  }) async {
    // نضيف الـ base URL مرة واحدة هنا عشان كل أماكن التطبيق تاخد الـ full URL
    final fullPhotoUrl = photo.isNotEmpty && !photo.startsWith('http')
        ? '${ApiConstant.storageBaseUrl}$photo'
        : photo;
    await SharedPrefHelper.saveSecuredString(key: SharedPrefKeys.token, value: token);
    await SharedPrefHelper.saveData(key: SharedPrefKeys.userName, value: name);
    await SharedPrefHelper.saveData(key: SharedPrefKeys.userPhoto, value: fullPhotoUrl);
    await SharedPrefHelper.saveData(key: SharedPrefKeys.userGender, value: gender);
    await SharedPrefHelper.saveData(key: SharedPrefKeys.userId, value: userId);
  }

  Future<ApiResult<void>> logout() async {
    try {
      await _apiServices.logout();
      await SharedPrefHelper.logout();
      return const Success(null);
    } catch (e) {
      return Failure(ApiErrorHandler.handle(e));
    }
  }

  Future<ApiResult<ChangePasswordResponse>> changePassword(ChangePasswordRequest request) async {
    try {
      final response = await _apiServices.changePassword(request);
      return Success(response);
    } catch (e) {
      return Failure(ApiErrorHandler.handle(e));
    }
  }

  Future<ApiResult<void>> deleteAccount() async {
    try {
      await _apiServices.deleteAccount();
      await SharedPrefHelper.clearAllData();
      await SharedPrefHelper.clearAllSecuredData();
      return const Success(null);
    } catch (e) {
      return Failure(ApiErrorHandler.handle(e));
    }
  }
}
