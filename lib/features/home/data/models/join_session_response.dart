import 'package:json_annotation/json_annotation.dart';

part 'join_session_response.g.dart';

@JsonSerializable()
class JoinSessionResponse {
  final bool? status;
  final String? message;
  final JoinSessionData? data;

  JoinSessionResponse({this.status, this.message, this.data});

  factory JoinSessionResponse.fromJson(Map<String, dynamic> json) =>
      _$JoinSessionResponseFromJson(json);
}

@JsonSerializable()
class JoinSessionData {
  @JsonKey(name: 'agora_token')
  final String? agoraToken;
  @JsonKey(name: 'channel_name')
  final String? channelName;
  @JsonKey(name: 'app_id')
  final String? appId;
  final int? uid;
  @JsonKey(name: 'max_minutes_allowed')
  final int? maxMinutesAllowed;
  @JsonKey(name: 'is_recording')
  final bool? isRecording;

  JoinSessionData({
    this.agoraToken,
    this.channelName,
    this.appId,
    this.uid,
    this.maxMinutesAllowed,
    this.isRecording,
  });

  factory JoinSessionData.fromJson(Map<String, dynamic> json) =>
      _$JoinSessionDataFromJson(json);
}
