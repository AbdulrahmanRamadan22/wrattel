import 'package:json_annotation/json_annotation.dart';

part 'booking_response.g.dart';

@JsonSerializable()
class BookingUpcomingResponse {
  final bool? status;
  final String? message;
  final BookingPaginatedData? data;

  BookingUpcomingResponse({this.status, this.message, this.data});

  factory BookingUpcomingResponse.fromJson(Map<String, dynamic> json) =>
      _$BookingUpcomingResponseFromJson(json);
}

@JsonSerializable()
class BookingHistoryResponse {
  final bool? status;
  final String? message;
  final BookingPaginatedData? data;

  BookingHistoryResponse({this.status, this.message, this.data});

  factory BookingHistoryResponse.fromJson(Map<String, dynamic> json) =>
      _$BookingHistoryResponseFromJson(json);
}

@JsonSerializable()
class BookingPaginatedData {
  @JsonKey(name: 'current_page')
  final int? currentPage;
  final List<BookingModel>? data;
  @JsonKey(name: 'first_page_url')
  final String? firstPageUrl;
  final int? from;
  @JsonKey(name: 'last_page')
  final int? lastPage;
  @JsonKey(name: 'last_page_url')
  final String? lastPageUrl;
  @JsonKey(name: 'next_page_url')
  final String? nextPageUrl;
  final String? path;
  @JsonKey(name: 'per_page')
  final int? perPage;
  @JsonKey(name: 'prev_page_url')
  final String? prevPageUrl;
  final int? to;
  final int? total;

  BookingPaginatedData({
    this.currentPage,
    this.data,
    this.firstPageUrl,
    this.from,
    this.lastPage,
    this.lastPageUrl,
    this.nextPageUrl,
    this.path,
    this.perPage,
    this.prevPageUrl,
    this.to,
    this.total,
  });

  factory BookingPaginatedData.fromJson(Map<String, dynamic> json) =>
      _$BookingPaginatedDataFromJson(json);
}

@JsonSerializable()
class BookingModel {
  @JsonKey(name: 'booking_id')
  final int? bookingId;
  @JsonKey(name: 'slot_id')
  final int? slotId;
  final String? date;
  @JsonKey(name: 'start_time')
  final String? startTime;
  @JsonKey(name: 'end_time')
  final String? endTime;
  final String? time;
  @JsonKey(name: 'teacher_name')
  final String? teacherName;
  @JsonKey(name: 'teacher_photo')
  final String? teacherPhoto;
  @JsonKey(name: 'teacher_image_url')
  final String? teacherImageUrl;
  @JsonKey(name: 'student_image_url')
  final String? studentImageUrl;
  final String? status;
  @JsonKey(name: 'recording_url')
  final String? recordingUrl;
  @JsonKey(name: 'is_reported')
  final bool? isReported;
  final dynamic duration;
  @JsonKey(name: 'call_id')
  final dynamic callId;
  @JsonKey(name: 'channel_name')
  final String? channelName;
  @JsonKey(name: 'can_join')
  final bool? canJoin;

  // Legacy fields
  @JsonKey(name: 'slot_details')
  final SlotDetails? slotDetailsField;
  @JsonKey(name: 'teacher')
  final BookingTeacher? teacherField;
  @JsonKey(name: 'session_record')
  final SessionRecord? sessionRecordField;
  @JsonKey(name: 'call_details')
  final CallDetails? callDetailsField;
  @JsonKey(name: 'is_past')
  final bool? isPastField;

  BookingModel({
    this.bookingId,
    this.slotId,
    this.date,
    this.startTime,
    this.endTime,
    this.time,
    this.teacherName,
    this.teacherPhoto,
    this.teacherImageUrl,
    this.studentImageUrl,
    this.status,
    this.recordingUrl,
    this.isReported,
    this.duration,
    this.callId,
    this.channelName,
    this.canJoin,
    SlotDetails? slotDetails,
    BookingTeacher? teacher,
    SessionRecord? sessionRecord,
    CallDetails? callDetails,
    bool? isPast,
  })  : slotDetailsField = slotDetails,
        teacherField = teacher,
        sessionRecordField = sessionRecord,
        callDetailsField = callDetails,
        isPastField = isPast;

  SlotDetails? get slotDetails =>
      slotDetailsField ??
      SlotDetails(
        id: slotId ?? bookingId,
        date: date,
        startTime: startTime ?? time?.split(' - ').firstOrNull?.trim(),
        endTime: endTime ?? time?.split(' - ').lastOrNull?.trim(),
      );

  BookingTeacher? get teacher =>
      teacherField ??
      BookingTeacher(
        id: null,
        name: teacherName,
        photo: teacherPhoto ?? teacherImageUrl,
      );

  CallDetails? get callDetails =>
      callDetailsField ??
      CallDetails(
        id: callId is int
            ? callId as int
            : (callId != null
                ? int.tryParse(callId.toString())
                : bookingId),
        channelName: channelName,
        canJoin: canJoin,
      );

  SessionRecord? get sessionRecord =>
      sessionRecordField ??
      SessionRecord(
        recordingUrl: recordingUrl,
        isAvailable: recordingUrl != null && recordingUrl!.isNotEmpty,
      );

  bool get isPast =>
      isPastField ??
      (status == 'completed' || status == 'missed' || status == 'cancelled');

  factory BookingModel.fromJson(Map<String, dynamic> json) =>
      _$BookingModelFromJson(json);
}

@JsonSerializable()
class SlotDetails {
  final int? id;
  final String? date;
  @JsonKey(name: 'start_time')
  final String? startTime;
  @JsonKey(name: 'end_time')
  final String? endTime;

  SlotDetails({this.id, this.date, this.startTime, this.endTime});

  factory SlotDetails.fromJson(Map<String, dynamic> json) =>
      _$SlotDetailsFromJson(json);
}

@JsonSerializable()
class SessionRecord {
  @JsonKey(name: 'recording_url')
  final String? recordingUrl;
  @JsonKey(name: 'is_available')
  final bool? isAvailable;

  SessionRecord({this.recordingUrl, this.isAvailable});

  factory SessionRecord.fromJson(Map<String, dynamic> json) =>
      _$SessionRecordFromJson(json);
}

@JsonSerializable()
class CallDetails {
  final int? id;
  @JsonKey(name: 'channel_name')
  final String? channelName;
  final String? status;
  @JsonKey(name: 'can_join')
  final bool? canJoin;

  CallDetails({this.id, this.channelName, this.status, this.canJoin});

  factory CallDetails.fromJson(Map<String, dynamic> json) =>
      _$CallDetailsFromJson(json);
}

@JsonSerializable()
class BookingTeacher {
  final int? id;
  final String? name;
  final String? photo;

  BookingTeacher({this.id, this.name, this.photo});

  factory BookingTeacher.fromJson(Map<String, dynamic> json) =>
      _$BookingTeacherFromJson(json);
}

// Deprecated legacy model kept for smooth transition
@JsonSerializable()
class BookingResponse {
  final bool? status;
  final String? message;
  final BookingData? data;

  BookingResponse({this.status, this.message, this.data});

  factory BookingResponse.fromJson(Map<String, dynamic> json) =>
      _$BookingResponseFromJson(json);
}

@JsonSerializable()
class BookingData {
  final List<BookingModel>? upcoming;
  final List<BookingModel>? history;

  BookingData({this.upcoming, this.history});

  factory BookingData.fromJson(Map<String, dynamic> json) =>
      _$BookingDataFromJson(json);
}
