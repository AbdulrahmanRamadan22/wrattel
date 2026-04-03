// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_update_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfileUpdateResponse _$ProfileUpdateResponseFromJson(
  Map<String, dynamic> json,
) => ProfileUpdateResponse(
  status: json['status'] as bool,
  message: json['message'] as String,
  data: ProfileUpdateData.fromJson(json['data'] as Map<String, dynamic>),
);

ProfileUpdateData _$ProfileUpdateDataFromJson(Map<String, dynamic> json) =>
    ProfileUpdateData(
      user: UserData.fromJson(json['user'] as Map<String, dynamic>),
      profile: StudentProfile.fromJson(json['profile'] as Map<String, dynamic>),
      photoUrl: json['photo_url'] as String?,
    );

UserData _$UserDataFromJson(Map<String, dynamic> json) => UserData(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  email: json['email'] as String,
  role: json['role'] as String,
);
