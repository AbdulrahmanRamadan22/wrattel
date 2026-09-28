import 'dart:io';
import 'package:dio/dio.dart';
import 'package:wrattel/core/networking/api_error_handler.dart';
import 'package:wrattel/core/networking/api_result.dart';
import 'package:wrattel/core/networking/api_services.dart';
import 'package:wrattel/features/Followers/data/models/add_follower_request.dart';
import 'package:wrattel/features/Followers/data/models/add_follower_response.dart';
import 'package:wrattel/features/Followers/data/models/followers_response.dart';
import 'package:wrattel/features/auth/data/models/send_otp_request.dart';
import 'package:wrattel/features/auth/data/models/verify_otp_request.dart';


class FollowerRepo {
  final ApiServices _apiServices;

  const FollowerRepo(this._apiServices);

  /// Add a new follower sub-account for the authenticated student
  Future<ApiResult<AddFollowerResponse>> addFollower(
    AddFollowerRequest request,
  ) async {
    try {
      final formData = await request.toFormData();
      final response = await _apiServices.addFollower(formData);
      return Success(response);
    } catch (e) {
      return Failure(ApiErrorHandler.handle(e));
    }
  }

  /// Get followers (dependents)
  Future<ApiResult<FollowersResponse>> getFollowers() async {
    try {
      final response = await _apiServices.getFollowers();
      return Success(response);
    } catch (e) {
      return Failure(ApiErrorHandler.handle(e));
    }
  }

  /// Send OTP to confirm follower email
  Future<ApiResult<dynamic>> sendFollowerOtp(
    String email,
  ) async {
    try {
      final response = await _apiServices.sendFollowerOtp(SendOtpRequest(email: email));
      return Success(response);
    } catch (e) {
      return Failure(ApiErrorHandler.handle(e));
    }
  }

  /// Check OTP for follower
  Future<ApiResult<dynamic>> checkFollowerOtp(
    String email,
    String otp,
  ) async {
    try {
      final response = await _apiServices.checkFollowerOtp(VerifyOtpRequest(email: email, otp: otp));
      return Success(response);
    } catch (e) {
      return Failure(ApiErrorHandler.handle(e));
    }
  }

  /// Update follower (dependent) details
  Future<ApiResult<dynamic>> updateFollower({
    required int id,
    String? name,
    String? phone,
    String? gender,
    String? address,
    String? qualification,
    String? professionalStatus,
    String? age,
    String? readingLevel,
    String? preferredTeacherLanguage,
    String? readingTrack,
    String? memorizedAmount,
    String? planName,
    String? readingType,
    String? teacherResponseSpeed,
    File? profilePhoto,
  }) async {
    try {
      String toEnglishNumbers(String str) {
        const arabicNumbers = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
        const englishNumbers = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
        String result = str;
        for (int i = 0; i < arabicNumbers.length; i++) {
          result = result.replaceAll(arabicNumbers[i], englishNumbers[i]);
        }
        return result;
      }

      final formData = FormData.fromMap({
        if (name != null && name.trim().isNotEmpty) 'name': name,
        if (phone != null && phone.trim().isNotEmpty) 'phone': toEnglishNumbers(phone),
        if (gender != null && gender.trim().isNotEmpty) 'gender': gender,
        if (address != null && address.trim().isNotEmpty) 'address': address,
        if (qualification != null && qualification.trim().isNotEmpty) 'qualification': qualification,
        if (professionalStatus != null && professionalStatus.trim().isNotEmpty) 'professional_status': professionalStatus,
        if (age != null && age.trim().isNotEmpty) 'age_group': toEnglishNumbers(age),
        if (readingLevel != null && readingLevel.trim().isNotEmpty) 'reading_level': readingLevel,
        if (preferredTeacherLanguage != null && preferredTeacherLanguage.trim().isNotEmpty) 'preferred_teacher_language': preferredTeacherLanguage,
        if (readingTrack != null && readingTrack.trim().isNotEmpty) 'reading_track': readingTrack,
        if (memorizedAmount != null && memorizedAmount.trim().isNotEmpty) 'memorized_amount': memorizedAmount,
        if (planName != null && planName.trim().isNotEmpty) 'plan_name': planName,
        if (readingType != null && readingType.trim().isNotEmpty) 'reading_type': readingType,
        if (teacherResponseSpeed != null && teacherResponseSpeed.trim().isNotEmpty) 'teacher_response_speed': teacherResponseSpeed,
        if (profilePhoto != null)
          'profile_photo_path': await MultipartFile.fromFile(
            profilePhoto.path,
            filename: profilePhoto.path.split('/').last,
          ),
      });

      final response = await _apiServices.updateFollower(id, formData);
      return Success(response);
    } catch (e) {
      return Failure(ApiErrorHandler.handle(e));
    }
  }

  /// Delete (unfollow) a dependent by ID
  Future<ApiResult<void>> deleteFollower(int id) async {
    try {
      await _apiServices.deleteFollower(id);
      return const Success(null);
    } catch (e) {
      return Failure(ApiErrorHandler.handle(e));
    }
  }
}
