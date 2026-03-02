// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BookingResponse _$BookingResponseFromJson(Map<String, dynamic> json) =>
    BookingResponse(
      status: json['status'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : BookingData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$BookingResponseToJson(BookingResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'data': instance.data,
    };

BookingData _$BookingDataFromJson(Map<String, dynamic> json) => BookingData(
  currentPage: (json['current_page'] as num?)?.toInt(),
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => BookingModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  lastPage: (json['last_page'] as num?)?.toInt(),
  total: (json['total'] as num?)?.toInt(),
);

Map<String, dynamic> _$BookingDataToJson(BookingData instance) =>
    <String, dynamic>{
      'current_page': instance.currentPage,
      'data': instance.data,
      'last_page': instance.lastPage,
      'total': instance.total,
    };

BookingModel _$BookingModelFromJson(Map<String, dynamic> json) => BookingModel(
  bookingId: (json['booking_id'] as num?)?.toInt(),
  slotId: (json['slot_id'] as num?)?.toInt(),
  date: json['date'] as String?,
  startTime: json['start_time'] as String?,
  endTime: json['end_time'] as String?,
  status: json['status'] as String?,
  deductedMinutes: (json['deducted_minutes'] as num?)?.toInt(),
  teacher: json['teacher'] == null
      ? null
      : BookingTeacher.fromJson(json['teacher'] as Map<String, dynamic>),
  callSessionId: (json['call_session_id'] as num?)?.toInt(),
  channelName: json['channel_name'] as String?,
  sessionStatus: json['session_status'] as String?,
  canJoinNow: json['can_join_now'] as bool?,
);

Map<String, dynamic> _$BookingModelToJson(BookingModel instance) =>
    <String, dynamic>{
      'booking_id': instance.bookingId,
      'slot_id': instance.slotId,
      'date': instance.date,
      'start_time': instance.startTime,
      'end_time': instance.endTime,
      'status': instance.status,
      'deducted_minutes': instance.deductedMinutes,
      'teacher': instance.teacher,
      'call_session_id': instance.callSessionId,
      'channel_name': instance.channelName,
      'session_status': instance.sessionStatus,
      'can_join_now': instance.canJoinNow,
    };

BookingTeacher _$BookingTeacherFromJson(Map<String, dynamic> json) =>
    BookingTeacher(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      photo: json['photo'] as String?,
    );

Map<String, dynamic> _$BookingTeacherToJson(BookingTeacher instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'photo': instance.photo,
    };
