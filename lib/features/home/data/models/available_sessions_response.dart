import 'package:json_annotation/json_annotation.dart';

part 'available_sessions_response.g.dart';

@JsonSerializable()
class AvailableSessionsResponse {
  final bool? status;
  final String? message;
  final AvailableSessionsData? data;

  AvailableSessionsResponse({this.status, this.message, this.data});

  factory AvailableSessionsResponse.fromJson(Map<String, dynamic> json) =>
      _$AvailableSessionsResponseFromJson(json);
}

@JsonSerializable()
class AvailableSessionsData {
  @JsonKey(name: 'current_page')
  final int? currentPage;
  final List<SessionModel>? data;

  AvailableSessionsData({this.currentPage, this.data});

  factory AvailableSessionsData.fromJson(Map<String, dynamic> json) =>
      _$AvailableSessionsDataFromJson(json);
}

@JsonSerializable()
class SessionModel {
  final int? id;
  @JsonKey(name: 'teacher_id')
  final int? teacherId;
  final String? title;
  @JsonKey(name: 'teacher_name')
  final String? teacherName;
  @JsonKey(name: 'teacher_avatar')
  final String? teacherAvatar;
  final String? status;
  @JsonKey(name: 'start_at')
  final String? startAt;
  @JsonKey(name: 'end_at')
  final String? endAt;
  @JsonKey(name: 'duration_minutes')
  final int? durationMinutes;
  @JsonKey(name: 'is_joinable')
  final bool? isJoinable;

  @JsonKey(name: 'participants_count')
  final int? participantsCount;

  SessionModel({
    this.id,
    this.teacherId,
    this.title,
    this.teacherName,
    this.teacherAvatar,
    this.status,
    this.startAt,
    this.endAt,
    this.durationMinutes,
    this.isJoinable,
    this.participantsCount,
  });

  int? get duration => durationMinutes;
  String? get startTime => startAt;

  factory SessionModel.fromJson(Map<String, dynamic> json) =>
      _$SessionModelFromJson(json);
}
