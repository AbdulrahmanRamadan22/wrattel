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
  @JsonKey(name: 'current_page')
  final int? currentPage;
  final List<BookingModel>? data;
  @JsonKey(name: 'last_page')
  final int? lastPage;
  final int? total;

  BookingData({this.currentPage, this.data, this.lastPage, this.total});

  factory BookingData.fromJson(Map<String, dynamic> json) =>
      _$BookingDataFromJson(json);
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
  final String? status;
  @JsonKey(name: 'deducted_minutes')
  final int? deductedMinutes;
  final BookingTeacher? teacher;
  @JsonKey(name: 'call_session_id')
  final int? callSessionId;
  @JsonKey(name: 'channel_name')
  final String? channelName;
  @JsonKey(name: 'session_status')
  final String? sessionStatus;
  @JsonKey(name: 'can_join_now')
  final bool? canJoinNow;

  BookingModel({
    this.bookingId,
    this.slotId,
    this.date,
    this.startTime,
    this.endTime,
    this.status,
    this.deductedMinutes,
    this.teacher,
    this.callSessionId,
    this.channelName,
    this.sessionStatus,
    this.canJoinNow,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) =>
      _$BookingModelFromJson(json);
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
