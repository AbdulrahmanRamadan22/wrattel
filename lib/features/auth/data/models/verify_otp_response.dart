import 'package:json_annotation/json_annotation.dart';

part 'verify_otp_response.g.dart';

@JsonSerializable()
class VerifyOtpResponse {
  final bool status;
  final String message;
  final VerifyOtpData? data;

  const VerifyOtpResponse({
    required this.status,
    required this.message,
    this.data,
  });

  factory VerifyOtpResponse.fromJson(Map<String, dynamic> json) =>
      _$VerifyOtpResponseFromJson(json);
}

@JsonSerializable()
class VerifyOtpData {
  final String? email;

  @JsonKey(name: 'is_verified')
  final bool? isVerified;

  @JsonKey(name: 'can_resume')
  final bool? canResume;

  @JsonKey(name: 'registration_token')
  final String? registrationToken;

  @JsonKey(name: 'registration_expires_at')
  final String? registrationExpiresAt;

  @JsonKey(name: 'registration_expires_in_seconds')
  final int? registrationExpiresInSeconds;

  const VerifyOtpData({
    this.email,
    this.isVerified,
    this.canResume,
    this.registrationToken,
    this.registrationExpiresAt,
    this.registrationExpiresInSeconds,
  });

  factory VerifyOtpData.fromJson(Map<String, dynamic> json) =>
      _$VerifyOtpDataFromJson(json);
}