// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BookingUpcomingResponse _$BookingUpcomingResponseFromJson(
  Map<String, dynamic> json,
) => BookingUpcomingResponse(
  status: json['status'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : BookingPaginatedData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$BookingUpcomingResponseToJson(
  BookingUpcomingResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'message': instance.message,
  'data': instance.data,
};

BookingHistoryResponse _$BookingHistoryResponseFromJson(
  Map<String, dynamic> json,
) => BookingHistoryResponse(
  status: json['status'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : BookingPaginatedData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$BookingHistoryResponseToJson(
  BookingHistoryResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'message': instance.message,
  'data': instance.data,
};

BookingPaginatedData _$BookingPaginatedDataFromJson(
  Map<String, dynamic> json,
) => BookingPaginatedData(
  currentPage: (json['current_page'] as num?)?.toInt(),
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => BookingModel.fromJson(e as Map<String, dynamic>))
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

Map<String, dynamic> _$BookingPaginatedDataToJson(
  BookingPaginatedData instance,
) => <String, dynamic>{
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

BookingModel _$BookingModelFromJson(Map<String, dynamic> json) => BookingModel(
  bookingId: (json['booking_id'] as num?)?.toInt(),
  slotId: (json['slot_id'] as num?)?.toInt(),
  date: json['date'] as String?,
  startTime: json['start_time'] as String?,
  endTime: json['end_time'] as String?,
  time: json['time'] as String?,
  teacherName: json['teacher_name'] as String?,
  teacherPhoto: json['teacher_photo'] as String?,
  teacherImageUrl: json['teacher_image_url'] as String?,
  studentImageUrl: json['student_image_url'] as String?,
  status: json['status'] as String?,
  recordingUrl: json['recording_url'] as String?,
  isReported: json['is_reported'] as bool?,
  duration: json['duration'],
  callId: json['call_id'],
  channelName: json['channel_name'] as String?,
  canJoin: json['can_join'] as bool?,
  slotDetails: json['slotDetails'] == null
      ? null
      : SlotDetails.fromJson(json['slotDetails'] as Map<String, dynamic>),
  teacher: json['teacher'] == null
      ? null
      : BookingTeacher.fromJson(json['teacher'] as Map<String, dynamic>),
  sessionRecord: json['sessionRecord'] == null
      ? null
      : SessionRecord.fromJson(json['sessionRecord'] as Map<String, dynamic>),
  callDetails: json['callDetails'] == null
      ? null
      : CallDetails.fromJson(json['callDetails'] as Map<String, dynamic>),
  isPast: json['isPast'] as bool?,
);

Map<String, dynamic> _$BookingModelToJson(BookingModel instance) =>
    <String, dynamic>{
      'booking_id': instance.bookingId,
      'slot_id': instance.slotId,
      'date': instance.date,
      'start_time': instance.startTime,
      'end_time': instance.endTime,
      'time': instance.time,
      'teacher_name': instance.teacherName,
      'teacher_photo': instance.teacherPhoto,
      'teacher_image_url': instance.teacherImageUrl,
      'student_image_url': instance.studentImageUrl,
      'status': instance.status,
      'recording_url': instance.recordingUrl,
      'is_reported': instance.isReported,
      'duration': instance.duration,
      'call_id': instance.callId,
      'channel_name': instance.channelName,
      'can_join': instance.canJoin,
      'slotDetails': instance.slotDetails,
      'teacher': instance.teacher,
      'callDetails': instance.callDetails,
      'sessionRecord': instance.sessionRecord,
      'isPast': instance.isPast,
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
