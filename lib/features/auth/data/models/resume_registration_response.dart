import 'package:json_annotation/json_annotation.dart';

part 'resume_registration_response.g.dart';

@JsonSerializable()
class ResumeRegistrationResponse {
  final bool status;
  final String message;

  @JsonKey(name: 'requires_otp')
  final bool? requiresOtp;

  final ResumeRegistrationData? data;

  const ResumeRegistrationResponse({
    required this.status,
    required this.message,
    this.requiresOtp,
    this.data,
  });

  factory ResumeRegistrationResponse.fromJson(Map<String, dynamic> json) =>
      _$ResumeRegistrationResponseFromJson(json);
}

@JsonSerializable()
class ResumeRegistrationData {
  final String? email;

  @JsonKey(name: 'can_resume')
  final bool? canResume;

  @JsonKey(name: 'already_verified')
  final bool? alreadyVerified;

  @JsonKey(name: 'registration_expires_at')
  final String? registrationExpiresAt;

  @JsonKey(name: 'remaining_seconds')
  final int? remainingSeconds;

  const ResumeRegistrationData({
    this.email,
    this.canResume,
    this.alreadyVerified,
    this.registrationExpiresAt,
    this.remainingSeconds,
  });

  factory ResumeRegistrationData.fromJson(Map<String, dynamic> json) =>
      _$ResumeRegistrationDataFromJson(json);
}
