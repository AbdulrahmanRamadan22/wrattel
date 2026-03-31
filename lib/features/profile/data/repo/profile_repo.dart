import 'package:dio/dio.dart';
import 'package:wrattel/core/networking/api_result.dart';
import 'package:wrattel/core/networking/api_services.dart';
import 'package:wrattel/core/networking/api_error_handler.dart';
import 'package:wrattel/features/profile/data/models/profile_response.dart';
import 'package:wrattel/features/profile/data/models/profile_update_response.dart';
import 'package:wrattel/features/home/data/models/tracks_response.dart';
import 'dart:io';

class ProfileRepo {
  final ApiServices _apiServices;

  ProfileRepo(this._apiServices);

  Future<ApiResult<ProfileResponse>> getProfile() async {
    try {
      final response = await _apiServices.getProfile();
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<ProfileUpdateResponse>> updateProfile({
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
        if (name != null) 'name': name,
        if (phone != null) 'phone': toEnglishNumbers(phone),
        if (gender != null) 'gender': gender,
        if (address != null) 'address': address,
        if (qualification != null) 'qualification': qualification,
        if (professionalStatus != null) 'professional_status': professionalStatus,
        if (age != null) 'age_group': toEnglishNumbers(age),
        if (readingLevel != null) 'reading_level': readingLevel,
        if (preferredTeacherLanguage != null) 'preferred_teacher_language': preferredTeacherLanguage,
        if (readingTrack != null) 'reading_track': readingTrack,
        if (memorizedAmount != null) 'memorized_amount': memorizedAmount,
        if (planName != null) 'plan_name': planName,
        if (readingType != null) 'reading_type': readingType,
        if (teacherResponseSpeed != null) 'teacher_response_speed': teacherResponseSpeed,
        if (profilePhoto != null)
          'profile_photo_path': await MultipartFile.fromFile(
            profilePhoto.path,
            filename: profilePhoto.path.split('/').last,
          ),
      });

      final response = await _apiServices.updateProfile(formData);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<TracksResponse>> getTracks() async {
    try {
      final response = await _apiServices.getTracks(1, 100);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }
}
