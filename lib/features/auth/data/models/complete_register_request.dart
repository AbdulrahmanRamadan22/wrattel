import 'dart:io';

import 'package:dio/dio.dart';

class CompleteRegisterRequest {
  final String name;
  final String email;
  final String phone;
  final String address;
  final String gender;
  final int countryId;
  final String? qualification;
  final String? professionalStatus;
  final String password;
  final String passwordConfirmation;
  final File? profilePhoto;

  CompleteRegisterRequest({
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.gender,
    required this.countryId,
    this.qualification,
    this.professionalStatus,
    required this.password,
    required this.passwordConfirmation,
    this.profilePhoto, // ✅ optional مش required
  });

  Future<FormData> toFormData() async {
    final map = <String, dynamic>{
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'gender': gender,
      'country_id': countryId.toString(),
      'password': password,
      'password_confirmation': passwordConfirmation,
    };

    if (qualification != null) {
      map['qualification'] = qualification;
    }

    if (professionalStatus != null) {
      map['professional_status'] = professionalStatus;
    }

    // ✅ لو في صورة بس ابعتها، لو لأ متبعتش الـ field خالص
    if (profilePhoto != null) {
      map['profile_photo_path'] = await MultipartFile.fromFile(
        profilePhoto!.path,
        filename: profilePhoto!.path.split('/').last,
      );
    }

    return FormData.fromMap(map);
  }
}