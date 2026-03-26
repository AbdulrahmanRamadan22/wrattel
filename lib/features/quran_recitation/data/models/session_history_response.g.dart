// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_history_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionHistoryResponse _$SessionHistoryResponseFromJson(
  Map<String, dynamic> json,
) => SessionHistoryResponse(
  status: json['status'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : SessionHistoryData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$SessionHistoryResponseToJson(
  SessionHistoryResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'message': instance.message,
  'data': instance.data,
};

SessionHistoryData _$SessionHistoryDataFromJson(Map<String, dynamic> json) =>
    SessionHistoryData(
      currentPage: (json['current_page'] as num?)?.toInt(),
      data: (json['data'] as List<dynamic>?)
          ?.map((e) => SessionHistoryModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      firstPageUrl: json['first_page_url'] as String?,
      from: (json['from'] as num?)?.toInt(),
      lastPage: (json['last_page'] as num?)?.toInt(),
      lastPageUrl: json['last_page_url'] as String?,
      nextPageUrl: json['next_page_url'] as String?,
      path: json['path'] as String?,
      perPage: (json['per_page'] as num?)?.toInt(),
      prevPageUrl: json['prev_page_url'] as String?,
      to: (json['to'] as num?)?.toInt(),
      total: (json['total'] as num?)?.toInt(),
    );

Map<String, dynamic> _$SessionHistoryDataToJson(SessionHistoryData instance) =>
    <String, dynamic>{
      'current_page': instance.currentPage,
      'data': instance.data,
      'first_page_url': instance.firstPageUrl,
      'from': instance.from,
      'last_page': instance.lastPage,
      'last_page_url': instance.lastPageUrl,
      'next_page_url': instance.nextPageUrl,
      'path': instance.path,
      'per_page': instance.perPage,
      'prev_page_url': instance.prevPageUrl,
      'to': instance.to,
      'total': instance.total,
    };

SessionHistoryModel _$SessionHistoryModelFromJson(Map<String, dynamic> json) =>
    SessionHistoryModel(
      id: (json['id'] as num?)?.toInt(),
      title: json['title'] as String?,
      teacherName: json['teacher_name'] as String?,
      teacherAvatar: json['teacher_avatar'] as String?,
      startAt: json['start_at'] as String?,
      endAt: json['end_at'] as String?,
      recordingUrl: json['recording_url'] as String?,
      myAttendance: json['my_attendance'] == null
          ? null
          : SessionAttendanceModel.fromJson(
              json['my_attendance'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$SessionHistoryModelToJson(
  SessionHistoryModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'teacher_name': instance.teacherName,
  'teacher_avatar': instance.teacherAvatar,
  'start_at': instance.startAt,
  'end_at': instance.endAt,
  'recording_url': instance.recordingUrl,
  'my_attendance': instance.myAttendance,
};

SessionAttendanceModel _$SessionAttendanceModelFromJson(
  Map<String, dynamic> json,
) => SessionAttendanceModel(
  joinedAt: json['joined_at'] as String?,
  leftAt: json['left_at'] as String?,
  durationMinutes: json['duration_minutes'] as num?,
);

Map<String, dynamic> _$SessionAttendanceModelToJson(
  SessionAttendanceModel instance,
) => <String, dynamic>{
  'joined_at': instance.joinedAt,
  'left_at': instance.leftAt,
  'duration_minutes': instance.durationMinutes,
};
