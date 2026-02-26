import 'package:json_annotation/json_annotation.dart';
import 'complete_register_response.dart';

part 'login_response.g.dart';

@JsonSerializable()
class LoginResponse {
  final bool status;
  final String message;
  final LoginData data;

  const LoginResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseFromJson(json);
}

@JsonSerializable()
class LoginData {
  final RegisteredUser user;
  final RegisteredProfile profile;
  final String token;

  const LoginData({
    required this.user,
    required this.profile,
    required this.token,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) =>
      _$LoginDataFromJson(json);
}
