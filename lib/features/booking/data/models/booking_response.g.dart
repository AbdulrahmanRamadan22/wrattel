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
  upcoming: (json['upcoming'] as List<dynamic>?)
      ?.map((e) => BookingModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  history: (json['history'] as List<dynamic>?)
      ?.map((e) => BookingModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$BookingDataToJson(BookingData instance) =>
    <String, dynamic>{
      'upcoming': instance.upcoming,
      'history': instance.history,
    };

BookingModel _$BookingModelFromJson(Map<String, dynamic> json) => BookingModel(
  bookingId: (json['booking_id'] as num?)?.toInt(),
  status: json['status'] as String?,
  slotDetails: json['slot_details'] == null
      ? null
      : SlotDetails.fromJson(json['slot_details'] as Map<String, dynamic>),
  teacher: json['teacher'] == null
      ? null
      : BookingTeacher.fromJson(json['teacher'] as Map<String, dynamic>),
  sessionRecord: json['session_record'] == null
      ? null
      : SessionRecord.fromJson(json['session_record'] as Map<String, dynamic>),
  isPast: json['is_past'] as bool?,
  callDetails: json['call_details'] == null
      ? null
      : CallDetails.fromJson(json['call_details'] as Map<String, dynamic>),
);

Map<String, dynamic> _$BookingModelToJson(BookingModel instance) =>
    <String, dynamic>{
      'booking_id': instance.bookingId,
      'status': instance.status,
      'slot_details': instance.slotDetails,
      'teacher': instance.teacher,
      'session_record': instance.sessionRecord,
      'is_past': instance.isPast,
      'call_details': instance.callDetails,
    };

SlotDetails _$SlotDetailsFromJson(Map<String, dynamic> json) => SlotDetails(
  id: (json['id'] as num?)?.toInt(),
  date: json['date'] as String?,
  startTime: json['start_time'] as String?,
  endTime: json['end_time'] as String?,
);

Map<String, dynamic> _$SlotDetailsToJson(SlotDetails instance) =>
    <String, dynamic>{
      'id': instance.id,
      'date': instance.date,
      'start_time': instance.startTime,
      'end_time': instance.endTime,
    };

SessionRecord _$SessionRecordFromJson(Map<String, dynamic> json) =>
    SessionRecord(
      recordingUrl: json['recording_url'] as String?,
      isAvailable: json['is_available'] as bool?,
    );

Map<String, dynamic> _$SessionRecordToJson(SessionRecord instance) =>
    <String, dynamic>{
      'recording_url': instance.recordingUrl,
      'is_available': instance.isAvailable,
    };

CallDetails _$CallDetailsFromJson(Map<String, dynamic> json) => CallDetails(
  id: (json['id'] as num?)?.toInt(),
  channelName: json['channel_name'] as String?,
  status: json['status'] as String?,
  canJoin: json['can_join'] as bool?,
);

Map<String, dynamic> _$CallDetailsToJson(CallDetails instance) =>
    <String, dynamic>{
      'id': instance.id,
      'channel_name': instance.channelName,
      'status': instance.status,
      'can_join': instance.canJoin,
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
