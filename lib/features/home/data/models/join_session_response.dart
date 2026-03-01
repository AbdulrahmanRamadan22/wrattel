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

  JoinSessionData({this.agoraToken, this.channelName, this.appId, this.uid});

  factory JoinSessionData.fromJson(Map<String, dynamic> json) =>
      _$JoinSessionDataFromJson(json);
}
