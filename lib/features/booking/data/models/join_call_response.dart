import 'package:json_annotation/json_annotation.dart';
import 'package:wrattel/features/home/data/models/join_session_response.dart';

part 'join_call_response.g.dart';

@JsonSerializable()
class JoinCallResponse {
  final bool? status;
  final String? message;
  final JoinCallData? data;

  JoinCallResponse({this.status, this.message, this.data});

  factory JoinCallResponse.fromJson(Map<String, dynamic> json) =>
      _$JoinCallResponseFromJson(json);

  // Convert to JoinSessionResponse for compatibility with VoiceSessionScreen
  JoinSessionResponse toJoinSessionResponse() {
    return JoinSessionResponse(
      status: status,
      message: message,
      data: data != null ? JoinSessionData(
        agoraToken: data!.agoraToken,
        channelName: data!.channelName,
        appId: data!.appId,
        uid: data!.uid,
        maxMinutesAllowed: data!.maxMinutesAllowed ?? 30,
        teacherName: data!.teacherName,
        teacherImage: data!.teacherImage,
      ) : null,
    );
  }
}

@JsonSerializable()
class JoinCallData {
  @JsonKey(name: 'call_session_id')
  final int? callSessionId;
  @JsonKey(name: 'channel_name')
  final String? channelName;
  @JsonKey(name: 'agora_token')
  final String? agoraToken;
  @JsonKey(name: 'app_id')
  final String? appId;
  final int? uid;
  @JsonKey(name: 'max_minutes_allowed')
  final int? maxMinutesAllowed;
  @JsonKey(name: 'teacher_name')
  final String? teacherName;
  @JsonKey(name: 'teacher_image')
  final String? teacherImage;

  JoinCallData({
    this.callSessionId,
    this.channelName,
    this.agoraToken,
    this.appId,
    this.uid,
    this.maxMinutesAllowed,
    this.teacherName,
    this.teacherImage,
  });

  factory JoinCallData.fromJson(Map<String, dynamic> json) =>
      _$JoinCallDataFromJson(pickJson(json));

  // Helper to handle potential nesting if any, though the user's JSON looks flat.
  static Map<String, dynamic> pickJson(Map<String, dynamic> json) => json;
}
