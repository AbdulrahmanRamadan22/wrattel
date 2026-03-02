import 'package:json_annotation/json_annotation.dart';

part 'book_slot_response.g.dart';

@JsonSerializable()
class BookSlotResponse {
  final bool? status;
  final String? message;
  final BookSlotData? data;

  BookSlotResponse({this.status, this.message, this.data});

  factory BookSlotResponse.fromJson(Map<String, dynamic> json) =>
      _$BookSlotResponseFromJson(json);
}

@JsonSerializable()
class BookSlotData {
  final BookSlotInfo? slot;
  final BookingInfo? booking;
  @JsonKey(name: 'call_session')
  final CallSessionInfo? callSession;

  BookSlotData({this.slot, this.booking, this.callSession});

  factory BookSlotData.fromJson(Map<String, dynamic> json) =>
      _$BookSlotDataFromJson(json);
}

@JsonSerializable()
class BookSlotInfo {
  final int? id;
  @JsonKey(name: 'teacher_id')
  final int? teacherId;
  final String? date;
  @JsonKey(name: 'start_time')
  final String? startTime;
  @JsonKey(name: 'end_time')
  final String? endTime;
  @JsonKey(name: 'is_booked')
  final bool? isBooked;

  BookSlotInfo({
    this.id,
    this.teacherId,
    this.date,
    this.startTime,
    this.endTime,
    this.isBooked,
  });

  factory BookSlotInfo.fromJson(Map<String, dynamic> json) =>
      _$BookSlotInfoFromJson(json);
}

@JsonSerializable()
class BookingInfo {
  @JsonKey(name: 'user_id')
  final int? userId;
  @JsonKey(name: 'teacher_slot_id')
  final int? teacherSlotId;
  @JsonKey(name: 'deducted_minutes')
  final int? deductedMinutes;
  final String? status;
  final int? id;

  BookingInfo({
    this.userId,
    this.teacherSlotId,
    this.deductedMinutes,
    this.status,
    this.id,
  });

  factory BookingInfo.fromJson(Map<String, dynamic> json) =>
      _$BookingInfoFromJson(json);
}

@JsonSerializable()
class CallSessionInfo {
  final int? id;
  @JsonKey(name: 'student_id')
  final int? studentId;
  @JsonKey(name: 'teacher_id')
  final int? teacherId;
  @JsonKey(name: 'channel_name')
  final String? channelName;
  final String? status;
  @JsonKey(name: 'started_at')
  final String? startedAt;

  CallSessionInfo({
    this.id,
    this.studentId,
    this.teacherId,
    this.channelName,
    this.status,
    this.startedAt,
  });

  factory CallSessionInfo.fromJson(Map<String, dynamic> json) =>
      _$CallSessionInfoFromJson(json);
}
