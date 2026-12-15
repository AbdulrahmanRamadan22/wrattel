// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resume_registration_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ResumeRegistrationResponse _$ResumeRegistrationResponseFromJson(
  Map<String, dynamic> json,
) => ResumeRegistrationResponse(
  status: json['status'] as bool,
  message: json['message'] as String,
  requiresOtp: json['requires_otp'] as bool?,
  data: json['data'] == null
      ? null
      : ResumeRegistrationData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ResumeRegistrationResponseToJson(
  ResumeRegistrationResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'message': instance.message,
  'requires_otp': instance.requiresOtp,
  'data': instance.data,
};

ResumeRegistrationData _$ResumeRegistrationDataFromJson(
  Map<String, dynamic> json,
) => ResumeRegistrationData(
  email: json['email'] as String?,
  canResume: json['can_resume'] as bool?,
  alreadyVerified: json['already_verified'] as bool?,
  registrationExpiresAt: json['registration_expires_at'] as String?,
  remainingSeconds: (json['remaining_seconds'] as num?)?.toInt(),
);

Map<String, dynamic> _$ResumeRegistrationDataToJson(
  ResumeRegistrationData instance,
) => <String, dynamic>{
  'email': instance.email,
  'can_resume': instance.canResume,
  'already_verified': instance.alreadyVerified,
  'registration_expires_at': instance.registrationExpiresAt,
  'remaining_seconds': instance.remainingSeconds,
};
