import 'package:json_annotation/json_annotation.dart';

part 'end_call_response.g.dart';

@JsonSerializable()
class EndCallResponse {
  final bool? status;
  final String? message;
  final EndCallData? data;

  EndCallResponse({this.status, this.message, this.data});

  factory EndCallResponse.fromJson(Map<String, dynamic> json) =>
      _$EndCallResponseFromJson(json);
}

@JsonSerializable()
class EndCallData {
  @JsonKey(name: 'call_duration_minutes')
  final int? callDurationMinutes;
  @JsonKey(name: 'student_remaining_minutes')
  final int? studentRemainingMinutes;

  @JsonKey(name: 'recording_url')
  final String? recordingUrl;

  EndCallData({
    this.callDurationMinutes,
    this.studentRemainingMinutes,
    this.recordingUrl,
  });

  factory EndCallData.fromJson(Map<String, dynamic> json) =>
      _$EndCallDataFromJson(json);
}
