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
import '../../../../core/networking/pusher_service.dart';
import '../../../../core/services/fcm_service.dart';
import '../models/complete_register_request.dart';
import '../models/complete_register_response.dart';
import '../models/countries_response.dart';
import '../models/forgot_password_response.dart';
import '../models/login_request.dart';
import '../models/login_response.dart';
import '../models/reset_password_request.dart';
import '../models/reset_password_response.dart';
import '../models/resume_registration_request.dart';
import '../models/resume_registration_response.dart';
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
      if (e is DioException && e.response?.statusCode == 429) {
        final data = e.response?.data;
        int? remainingSeconds;
        String? rawMsg;
        if (data is Map) {
          final rawRemaining = data['remaining_seconds'] ??
              (data['data'] is Map ? data['data']['remaining_seconds'] : null);
          if (rawRemaining != null) {
            remainingSeconds = int.tryParse(rawRemaining.toString());
          }
          rawMsg = data['message']?.toString() ?? data['error']?.toString();
        }
        final isGenericEnglish = rawMsg != null &&
            (rawMsg.toLowerCase().contains('too many attempts') ||
                rawMsg.toLowerCase().contains('too many requests') ||
                rawMsg.toLowerCase().contains('throttle'));
        final message = (rawMsg != null &&
                rawMsg.trim().isNotEmpty &&
                !isGenericEnglish)
            ? rawMsg
            : (remainingSeconds != null && remainingSeconds > 0
                ? 'تم تجاوز الحد المسموح به من الطلبات، يرجى الانتظار $remainingSeconds ثانية والمحاولة مرة أخرى.'
                : 'تم تجاوز الحد المسموح به من الطلبات، يرجى الانتظار قليلاً والمحاولة مرة أخرى.');
        return Success(
          SendOtpResponse(
            status: false,
            message: message,
            remainingSeconds: remainingSeconds,
          ),
        );
      }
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
      if (response.status &&
          response.data?.registrationToken != null &&
          response.data!.registrationToken!.isNotEmpty) {
        await saveRegistrationToken(
          token: response.data!.registrationToken!,
          email: response.data?.email ?? email,
        );
      }
      return Success(response);
    } catch (e) {
      return Failure(ApiErrorHandler.handle(e));
    }
  }

  /// Resume registration using saved registration token
  Future<ApiResult<ResumeRegistrationResponse>> resumeRegistration({
    required String email,
    required String registrationToken,
  }) async {
    try {
      final response = await _apiServices.resumeRegistration(
        ResumeRegistrationRequest(
          email: email,
          registrationToken: registrationToken,
        ),
      );
      return Success(response);
    } catch (e) {
      if (e is DioException && e.response?.data is Map) {
        final data = Map<String, dynamic>.from(e.response!.data as Map);
        final statusCode = e.response?.statusCode;
        final requiresOtp = data['requires_otp'] == true;
        if (requiresOtp ||
            statusCode == 400 ||
            statusCode == 401 ||
            statusCode == 403 ||
            statusCode == 404 ||
            statusCode == 422) {
          return Success(
            ResumeRegistrationResponse(
              status: false,
              message: data['message']?.toString() ?? '',
              requiresOtp: true,
            ),
          );
        }
      }
      return Failure(ApiErrorHandler.handle(e));
    }
  }

  Future<void> saveRegistrationToken({
    required String token,
    required String email,
  }) async {
    await SharedPrefHelper.saveSecuredString(
      key: SharedPrefKeys.registrationToken,
      value: token,
    );
    await SharedPrefHelper.saveSecuredString(
      key: SharedPrefKeys.registrationEmail,
      value: email,
    );
  }

  Future<String> getSavedRegistrationToken() async {
    return await SharedPrefHelper.getSecuredString(
      key: SharedPrefKeys.registrationToken,
    );
  }

  Future<String> getSavedRegistrationEmail() async {
    return await SharedPrefHelper.getSecuredString(
      key: SharedPrefKeys.registrationEmail,
    );
  }

  Future<void> clearRegistrationToken() async {
    await SharedPrefHelper.removeSecuredData(
      key: SharedPrefKeys.registrationToken,
    );
    await SharedPrefHelper.removeSecuredData(
      key: SharedPrefKeys.registrationEmail,
    );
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
      var effectiveRequest = request;
      if (effectiveRequest.registrationToken == null ||
          effectiveRequest.registrationToken!.isEmpty) {
        final savedToken = await getSavedRegistrationToken();
        if (savedToken.isNotEmpty) {
          effectiveRequest = effectiveRequest.copyWith(
            registrationToken: savedToken,
          );
        }
      }
      final formData = await effectiveRequest.toFormData();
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
        if (e.response?.data is Map &&
            (e.response!.data as Map)['requires_otp'] == true) {
          await clearRegistrationToken();
        }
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
      await FcmService.instance.unregisterDeviceToken();
      PusherService().disconnect();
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
      await FcmService.instance.unregisterDeviceToken();
      PusherService().disconnect();
      await _apiServices.deleteAccount();
      await SharedPrefHelper.logout();
      return const Success(null);
    } catch (e) {
      return Failure(ApiErrorHandler.handle(e));
    }
  }
}
