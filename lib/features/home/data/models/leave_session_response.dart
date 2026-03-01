import 'package:json_annotation/json_annotation.dart';

part 'leave_session_response.g.dart';

@JsonSerializable()
class LeaveSessionResponse {
  final bool? status;
  final String? message;
  final LeaveSessionData? data;

  LeaveSessionResponse({this.status, this.message, this.data});

  factory LeaveSessionResponse.fromJson(Map<String, dynamic> json) =>
      _$LeaveSessionResponseFromJson(json);
}

@JsonSerializable()
class LeaveSessionData {
  @JsonKey(name: 'duration_minutes')
  final double? durationMinutes;

  LeaveSessionData({this.durationMinutes});

  factory LeaveSessionData.fromJson(Map<String, dynamic> json) =>
      _$LeaveSessionDataFromJson(json);
}
