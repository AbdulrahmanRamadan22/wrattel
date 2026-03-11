// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'teacher_profile_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TeacherProfileResponse _$TeacherProfileResponseFromJson(
  Map<String, dynamic> json,
) => TeacherProfileResponse(
  status: json['status'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : TeacherModelPublic.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$TeacherProfileResponseToJson(
  TeacherProfileResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'message': instance.message,
  'data': instance.data,
};
