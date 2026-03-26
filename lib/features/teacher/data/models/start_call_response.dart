import 'package:json_annotation/json_annotation.dart';
import 'package:wrattel/features/home/data/models/join_session_response.dart';

part 'start_call_response.g.dart';

@JsonSerializable()
class StartCallResponse {
  final bool? status;
  final String? message;
  final StartCallData? data;

  StartCallResponse({this.status, this.message, this.data});

  factory StartCallResponse.fromJson(Map<String, dynamic> json) =>
      _$StartCallResponseFromJson(json);

  // Convert for compatibility with VoiceSessionScreen
  JoinSessionResponse toJoinSessionResponse() {
    return JoinSessionResponse(
      status: status,
      message: message,
      data: data != null ? JoinSessionData(
        agoraToken: data!.agoraToken,
        channelName: data!.channelName,
        appId: data!.appId,
        uid: data!.uid,
        maxMinutesAllowed: data!.maxMinutesAllowed,
        isRecording: data!.isRecording,
      ) : null,
    );
  }
}

@JsonSerializable()
class StartCallData {
  @JsonKey(name: 'call_id')
  final int? callId;
  @JsonKey(name: 'channel_name')
  final String? channelName;
  @JsonKey(name: 'agora_token')
  final String? agoraToken;
  @JsonKey(name: 'app_id')
  final String? appId;
  final int? uid;
  @JsonKey(name: 'max_minutes_allowed')
  final int? maxMinutesAllowed;
  @JsonKey(name: 'is_recording')
  final bool? isRecording;

  StartCallData({
    this.callId,
    this.channelName,
    this.agoraToken,
    this.appId,
    this.uid,
    this.maxMinutesAllowed,
    this.isRecording,
  });

  factory StartCallData.fromJson(Map<String, dynamic> json) =>
      _$StartCallDataFromJson(json);
}
