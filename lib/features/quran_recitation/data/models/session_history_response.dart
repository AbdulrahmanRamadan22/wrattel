import 'package:json_annotation/json_annotation.dart';

part 'session_history_response.g.dart';

@JsonSerializable()
class SessionHistoryResponse {
  final bool? status;
  final String? message;
  final SessionHistoryData? data;

  SessionHistoryResponse({
    this.status,
    this.message,
    this.data,
  });

  factory SessionHistoryResponse.fromJson(Map<String, dynamic> json) =>
      _$SessionHistoryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$SessionHistoryResponseToJson(this);
}

@JsonSerializable()
class SessionHistoryData {
  @JsonKey(name: 'current_page')
  final int? currentPage;
  final List<SessionHistoryModel>? data;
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

  SessionHistoryData({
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

  factory SessionHistoryData.fromJson(Map<String, dynamic> json) =>
      _$SessionHistoryDataFromJson(json);

  Map<String, dynamic> toJson() => _$SessionHistoryDataToJson(this);
}

@JsonSerializable()
class SessionHistoryModel {
  final int? id;
  final String? title;
  @JsonKey(name: 'teacher_name')
  final String? teacherName;
  @JsonKey(name: 'teacher_avatar')
  final String? teacherAvatar;
  @JsonKey(name: 'start_at')
  final String? startAt;
  @JsonKey(name: 'end_at')
  final String? endAt;
  @JsonKey(name: 'recording_url')
  final String? recordingUrl;
  @JsonKey(name: 'my_attendance')
  final SessionAttendanceModel? myAttendance;

  SessionHistoryModel({
    this.id,
    this.title,
    this.teacherName,
    this.teacherAvatar,
    this.startAt,
    this.endAt,
    this.recordingUrl,
    this.myAttendance,
  });

  factory SessionHistoryModel.fromJson(Map<String, dynamic> json) =>
      _$SessionHistoryModelFromJson(json);

  Map<String, dynamic> toJson() => _$SessionHistoryModelToJson(this);
}

@JsonSerializable()
class SessionAttendanceModel {
  @JsonKey(name: 'joined_at')
  final String? joinedAt;
  @JsonKey(name: 'left_at')
  final String? leftAt;
  @JsonKey(name: 'duration_minutes')
  final num? durationMinutes;

  SessionAttendanceModel({
    this.joinedAt,
    this.leftAt,
    this.durationMinutes,
  });

  factory SessionAttendanceModel.fromJson(Map<String, dynamic> json) =>
      _$SessionAttendanceModelFromJson(json);

  Map<String, dynamic> toJson() => _$SessionAttendanceModelToJson(this);
}
