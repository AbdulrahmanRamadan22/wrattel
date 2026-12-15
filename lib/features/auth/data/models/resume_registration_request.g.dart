// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'resume_registration_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ResumeRegistrationRequest _$ResumeRegistrationRequestFromJson(
  Map<String, dynamic> json,
) => ResumeRegistrationRequest(
  email: json['email'] as String,
  registrationToken: json['registration_token'] as String,
);

Map<String, dynamic> _$ResumeRegistrationRequestToJson(
  ResumeRegistrationRequest instance,
) => <String, dynamic>{
  'email': instance.email,
  'registration_token': instance.registrationToken,
};
