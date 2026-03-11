// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'end_call_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EndCallResponse _$EndCallResponseFromJson(Map<String, dynamic> json) =>
    EndCallResponse(
      status: json['status'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : EndCallData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$EndCallResponseToJson(EndCallResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'data': instance.data,
    };

EndCallData _$EndCallDataFromJson(Map<String, dynamic> json) => EndCallData(
  callDurationMinutes: (json['call_duration_minutes'] as num?)?.toInt(),
  studentRemainingMinutes: (json['student_remaining_minutes'] as num?)?.toInt(),
  recordingUrl: json['recording_url'] as String?,
);

Map<String, dynamic> _$EndCallDataToJson(EndCallData instance) =>
    <String, dynamic>{
      'call_duration_minutes': instance.callDurationMinutes,
      'student_remaining_minutes': instance.studentRemainingMinutes,
      'recording_url': instance.recordingUrl,
    };
