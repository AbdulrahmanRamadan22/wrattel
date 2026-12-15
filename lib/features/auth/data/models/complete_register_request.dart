import 'dart:io';

import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';

class CompleteRegisterRequest {
  final String name;
  final String email;
  final String phone;
  final String address;
  final String gender;
  final String birthDate;
  final int? countryId;
  final String? qualification;
  final String? professionalStatus;
  final String password;
  final String passwordConfirmation;
  final File? profilePhoto;
  @JsonKey(name: 'privacy_agree')
  final bool privacyAgree;
  @JsonKey(name: 'registration_token')
  final String? registrationToken;

  CompleteRegisterRequest(
    {
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.gender,
    required this.birthDate,
    this.countryId,
    this.qualification,
    this.professionalStatus,
    required this.password,
    required this.passwordConfirmation,
    this.profilePhoto, // ✅ optional مش required
    required this.privacyAgree,
    this.registrationToken,
  });

  CompleteRegisterRequest copyWith({
    String? registrationToken,
  }) {
    return CompleteRegisterRequest(
      name: name,
      email: email,
      phone: phone,
      address: address,
      gender: gender,
      birthDate: birthDate,
      countryId: countryId,
      qualification: qualification,
      professionalStatus: professionalStatus,
      password: password,
      passwordConfirmation: passwordConfirmation,
      profilePhoto: profilePhoto,
      privacyAgree: privacyAgree,
      registrationToken: registrationToken ?? this.registrationToken,
    );
  }

  Future<FormData> toFormData() async {
    final map = <String, dynamic>{
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'gender': gender,
      'birth_date': birthDate,
      'password': password,
      'password_confirmation': passwordConfirmation,
      'privacy_agree': privacyAgree ? 1 : 0,
    };

    if (countryId != null) {
      map['country_id'] = countryId.toString();
    }

    if (qualification != null) {
      map['qualification'] = qualification;
    }

    if (professionalStatus != null) {
      map['professional_status'] = professionalStatus;
    }

    if (registrationToken != null && registrationToken!.isNotEmpty) {
      map['registration_token'] = registrationToken;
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
