// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'leave_session_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LeaveSessionResponse _$LeaveSessionResponseFromJson(
  Map<String, dynamic> json,
) => LeaveSessionResponse(
  status: json['status'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : LeaveSessionData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$LeaveSessionResponseToJson(
  LeaveSessionResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'message': instance.message,
  'data': instance.data,
};

LeaveSessionData _$LeaveSessionDataFromJson(Map<String, dynamic> json) =>
    LeaveSessionData(
      durationMinutes: (json['duration_minutes'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$LeaveSessionDataToJson(LeaveSessionData instance) =>
    <String, dynamic>{'duration_minutes': instance.durationMinutes};
