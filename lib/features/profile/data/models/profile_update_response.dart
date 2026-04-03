import 'package:json_annotation/json_annotation.dart';
import 'profile_response.dart';

part 'profile_update_response.g.dart';

@JsonSerializable(createToJson: false)
class ProfileUpdateResponse {
  final bool status;
  final String message;
  final ProfileUpdateData data;

  const ProfileUpdateResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory ProfileUpdateResponse.fromJson(Map<String, dynamic> json) =>
      _$ProfileUpdateResponseFromJson(json);
}

@JsonSerializable(createToJson: false)
class ProfileUpdateData {
  @JsonKey(name: 'user')
  final UserData user;
  
  @JsonKey(name: 'profile')
  final StudentProfile profile;
  
  @JsonKey(name: 'photo_url')
  final String? photoUrl;

  const ProfileUpdateData({
    required this.user,
    required this.profile,
    this.photoUrl,
  });

  factory ProfileUpdateData.fromJson(Map<String, dynamic> json) =>
      _$ProfileUpdateDataFromJson(json);
}

@JsonSerializable(createToJson: false)
class UserData {
  final int id;
  final String name;
  final String email;
  final String role;

  const UserData({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory UserData.fromJson(Map<String, dynamic> json) =>
      _$UserDataFromJson(json);
}
