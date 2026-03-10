// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'available_sessions_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AvailableSessionsResponse _$AvailableSessionsResponseFromJson(
  Map<String, dynamic> json,
) => AvailableSessionsResponse(
  status: json['status'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : AvailableSessionsData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$AvailableSessionsResponseToJson(
  AvailableSessionsResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'message': instance.message,
  'data': instance.data,
};

AvailableSessionsData _$AvailableSessionsDataFromJson(
  Map<String, dynamic> json,
) => AvailableSessionsData(
  currentPage: (json['current_page'] as num?)?.toInt(),
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => SessionModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$AvailableSessionsDataToJson(
  AvailableSessionsData instance,
) => <String, dynamic>{
  'current_page': instance.currentPage,
  'data': instance.data,
};

SessionModel _$SessionModelFromJson(Map<String, dynamic> json) => SessionModel(
  id: (json['id'] as num?)?.toInt(),
  teacherId: (json['teacher_id'] as num?)?.toInt(),
  title: json['title'] as String?,
  teacherName: json['teacher_name'] as String?,
  teacherAvatar: json['teacher_avatar'] as String?,
  status: json['status'] as String?,
  startAt: json['start_at'] as String?,
  endAt: json['end_at'] as String?,
  durationMinutes: (json['duration_minutes'] as num?)?.toInt(),
  isJoinable: json['is_joinable'] as bool?,
  participantsCount: (json['participants_count'] as num?)?.toInt(),
);

Map<String, dynamic> _$SessionModelToJson(SessionModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'teacher_id': instance.teacherId,
      'title': instance.title,
      'teacher_name': instance.teacherName,
      'teacher_avatar': instance.teacherAvatar,
      'status': instance.status,
      'start_at': instance.startAt,
      'end_at': instance.endAt,
      'duration_minutes': instance.durationMinutes,
      'is_joinable': instance.isJoinable,
      'participants_count': instance.participantsCount,
    };
