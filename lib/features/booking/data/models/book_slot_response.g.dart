// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'book_slot_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BookSlotResponse _$BookSlotResponseFromJson(Map<String, dynamic> json) =>
    BookSlotResponse(
      status: json['status'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : BookSlotData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$BookSlotResponseToJson(BookSlotResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'data': instance.data,
    };

BookSlotData _$BookSlotDataFromJson(Map<String, dynamic> json) => BookSlotData(
  slot: json['slot'] == null
      ? null
      : BookSlotInfo.fromJson(json['slot'] as Map<String, dynamic>),
  booking: json['booking'] == null
      ? null
      : BookingInfo.fromJson(json['booking'] as Map<String, dynamic>),
  callSession: json['call_session'] == null
      ? null
      : CallSessionInfo.fromJson(json['call_session'] as Map<String, dynamic>),
);

Map<String, dynamic> _$BookSlotDataToJson(BookSlotData instance) =>
    <String, dynamic>{
      'slot': instance.slot,
      'booking': instance.booking,
      'call_session': instance.callSession,
    };

BookSlotInfo _$BookSlotInfoFromJson(Map<String, dynamic> json) => BookSlotInfo(
  id: (json['id'] as num?)?.toInt(),
  teacherId: (json['teacher_id'] as num?)?.toInt(),
  date: json['date'] as String?,
  startTime: json['start_time'] as String?,
  endTime: json['end_time'] as String?,
  isBooked: json['is_booked'] as bool?,
);

Map<String, dynamic> _$BookSlotInfoToJson(BookSlotInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'teacher_id': instance.teacherId,
      'date': instance.date,
      'start_time': instance.startTime,
      'end_time': instance.endTime,
      'is_booked': instance.isBooked,
    };

BookingInfo _$BookingInfoFromJson(Map<String, dynamic> json) => BookingInfo(
  userId: (json['user_id'] as num?)?.toInt(),
  teacherSlotId: (json['teacher_slot_id'] as num?)?.toInt(),
  deductedMinutes: (json['deducted_minutes'] as num?)?.toInt(),
  status: json['status'] as String?,
  id: (json['id'] as num?)?.toInt(),
);

Map<String, dynamic> _$BookingInfoToJson(BookingInfo instance) =>
    <String, dynamic>{
      'user_id': instance.userId,
      'teacher_slot_id': instance.teacherSlotId,
      'deducted_minutes': instance.deductedMinutes,
      'status': instance.status,
      'id': instance.id,
    };

CallSessionInfo _$CallSessionInfoFromJson(Map<String, dynamic> json) =>
    CallSessionInfo(
      id: (json['id'] as num?)?.toInt(),
      studentId: (json['student_id'] as num?)?.toInt(),
      teacherId: (json['teacher_id'] as num?)?.toInt(),
      channelName: json['channel_name'] as String?,
      status: json['status'] as String?,
      startedAt: json['started_at'] as String?,
    );

Map<String, dynamic> _$CallSessionInfoToJson(CallSessionInfo instance) =>
    <String, dynamic>{
      'id': instance.id,
      'student_id': instance.studentId,
      'teacher_id': instance.teacherId,
      'channel_name': instance.channelName,
      'status': instance.status,
      'started_at': instance.startedAt,
    };
