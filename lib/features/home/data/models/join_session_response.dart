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

  @JsonKey(name: 'teacher_name')
  final String? teacherName;
  @JsonKey(name: 'teacher_image')
  final String? teacherImage;

  JoinSessionData({
    this.agoraToken,
    this.channelName,
    this.appId,
    this.uid,
    this.maxMinutesAllowed,
    this.isRecording,
    this.teacherName,
    this.teacherImage,
  });

  factory JoinSessionData.fromJson(Map<String, dynamic> json) =>
      _$JoinSessionDataFromJson(json);

  // Helper method to determine the avatar URL securely without crashing
  String get displayAvatar {
    if (teacherImage != null && 
        teacherImage!.isNotEmpty && 
        !teacherImage!.contains('default-avatar')) {
      return teacherImage!;
    }
    
    final nameForAvatar = (teacherName != null && teacherName!.isNotEmpty) 
        ? teacherName! 
        : 'Teacher';
    return 'https://ui-avatars.com/api/?name=$nameForAvatar&background=random';
  }
}
