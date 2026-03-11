// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'join_session_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JoinSessionResponse _$JoinSessionResponseFromJson(Map<String, dynamic> json) =>
    JoinSessionResponse(
      status: json['status'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : JoinSessionData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$JoinSessionResponseToJson(
  JoinSessionResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'message': instance.message,
  'data': instance.data,
};

JoinSessionData _$JoinSessionDataFromJson(Map<String, dynamic> json) =>
    JoinSessionData(
      agoraToken: json['agora_token'] as String?,
      channelName: json['channel_name'] as String?,
      appId: json['app_id'] as String?,
      uid: (json['uid'] as num?)?.toInt(),
      maxMinutesAllowed: (json['max_minutes_allowed'] as num?)?.toInt(),
      isRecording: json['is_recording'] as bool?,
      teacherName: json['teacher_name'] as String?,
      teacherImage: json['teacher_image'] as String?,
    );

Map<String, dynamic> _$JoinSessionDataToJson(JoinSessionData instance) =>
    <String, dynamic>{
      'agora_token': instance.agoraToken,
      'channel_name': instance.channelName,
      'app_id': instance.appId,
      'uid': instance.uid,
      'max_minutes_allowed': instance.maxMinutesAllowed,
      'is_recording': instance.isRecording,
      'teacher_name': instance.teacherName,
      'teacher_image': instance.teacherImage,
    };
