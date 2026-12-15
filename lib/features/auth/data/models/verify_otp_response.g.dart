// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'verify_otp_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

VerifyOtpResponse _$VerifyOtpResponseFromJson(Map<String, dynamic> json) =>
    VerifyOtpResponse(
      status: json['status'] as bool,
      message: json['message'] as String,
      data: json['data'] == null
          ? null
          : VerifyOtpData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$VerifyOtpResponseToJson(VerifyOtpResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'data': instance.data,
    };

VerifyOtpData _$VerifyOtpDataFromJson(Map<String, dynamic> json) =>
    VerifyOtpData(
      email: json['email'] as String?,
      isVerified: json['is_verified'] as bool?,
      canResume: json['can_resume'] as bool?,
      registrationToken: json['registration_token'] as String?,
      registrationExpiresAt: json['registration_expires_at'] as String?,
      registrationExpiresInSeconds:
          (json['registration_expires_in_seconds'] as num?)?.toInt(),
    );

Map<String, dynamic> _$VerifyOtpDataToJson(VerifyOtpData instance) =>
    <String, dynamic>{
      'email': instance.email,
      'is_verified': instance.isVerified,
      'can_resume': instance.canResume,
      'registration_token': instance.registrationToken,
      'registration_expires_at': instance.registrationExpiresAt,
      'registration_expires_in_seconds': instance.registrationExpiresInSeconds,
    };
