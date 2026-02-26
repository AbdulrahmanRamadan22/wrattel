import 'package:json_annotation/json_annotation.dart';

part 'complete_register_response.g.dart';

@JsonSerializable()
class CompleteRegisterResponse {
  final bool status;
  final String message;
  final CompleteRegisterData data;

  const CompleteRegisterResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory CompleteRegisterResponse.fromJson(Map<String, dynamic> json) =>
      _$CompleteRegisterResponseFromJson(json);
}

@JsonSerializable()
class CompleteRegisterData {
  final RegisteredUser user;
  final RegisteredProfile profile;
  final String token;

  const CompleteRegisterData({
    required this.user,
    required this.profile,
    required this.token,
  });

  factory CompleteRegisterData.fromJson(Map<String, dynamic> json) =>
      _$CompleteRegisterDataFromJson(json);
}

@JsonSerializable()
class RegisteredUser {
  final int id;
  final String name;
  final String email;

  @JsonKey(name: 'email_verified_at')
  final String? emailVerifiedAt;

  final String role;

  @JsonKey(name: 'student_profile')
  final RegisteredProfile? studentProfile;

  @JsonKey(name: 'created_at')
  final String createdAt;

  @JsonKey(name: 'updated_at')
  final String updatedAt;

  const RegisteredUser({
    required this.id,
    required this.name,
    required this.email,
    this.emailVerifiedAt,
    required this.role,
    this.studentProfile,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RegisteredUser.fromJson(Map<String, dynamic> json) =>
      _$RegisteredUserFromJson(json);
}

@JsonSerializable()
class RegisteredProfile {
  final int id;

  @JsonKey(name: 'user_id')
  final int userId;

  @JsonKey(name: 'country_id')
  final dynamic countryId;

  final String phone;
  final String address;
  final String? qualification;

  @JsonKey(name: 'professional_status')
  final String? professionalStatus;

  final String gender;

  @JsonKey(name: 'profile_photo_path')
  final String? profilePhotoPath;

  @JsonKey(name: 'created_at')
  final String createdAt;

  @JsonKey(name: 'updated_at')
  final String updatedAt;

  const RegisteredProfile({
    required this.id,
    required this.userId,
    required this.countryId,
    required this.phone,
    required this.address,
    this.qualification,
    this.professionalStatus,
    required this.gender,
    this.profilePhotoPath,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RegisteredProfile.fromJson(Map<String, dynamic> json) =>
      _$RegisteredProfileFromJson(json);
}