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
  slotId: (json['slot_id'] as num?)?.toInt(),
  date: json['date'] as String?,
  startTime: json['start_time'] as String?,
  endTime: json['end_time'] as String?,
  fullDateTime: json['full_date_time'] as String?,
  status: json['status'] as String?,
  isPast: json['is_past'] as bool?,
  teacher: json['teacher'] == null
      ? null
      : BookingTeacher.fromJson(json['teacher'] as Map<String, dynamic>),
  callDetails: json['call_details'] == null
      ? null
      : CallDetails.fromJson(json['call_details'] as Map<String, dynamic>),
);

Map<String, dynamic> _$BookingModelToJson(BookingModel instance) =>
    <String, dynamic>{
      'booking_id': instance.bookingId,
      'slot_id': instance.slotId,
      'date': instance.date,
      'start_time': instance.startTime,
      'end_time': instance.endTime,
      'full_date_time': instance.fullDateTime,
      'status': instance.status,
      'is_past': instance.isPast,
      'teacher': instance.teacher,
      'call_details': instance.callDetails,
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
