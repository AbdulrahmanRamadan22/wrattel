import 'package:json_annotation/json_annotation.dart';

part 'booking_response.g.dart';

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

@JsonSerializable()
class BookingModel {
  @JsonKey(name: 'booking_id')
  final int? bookingId;
  final String? status;
  @JsonKey(name: 'slot_details')
  final SlotDetails? slotDetails;
  final BookingTeacher? teacher;
  @JsonKey(name: 'session_record')
  final SessionRecord? sessionRecord;
  @JsonKey(name: 'is_past')
  final bool? isPast;
  @JsonKey(name: 'call_details')
  final CallDetails? callDetails;

  BookingModel({
    this.bookingId,
    this.status,
    this.slotDetails,
    this.teacher,
    this.sessionRecord,
    this.isPast,
    this.callDetails,
  });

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
