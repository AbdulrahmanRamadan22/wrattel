// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'start_call_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StartCallResponse _$StartCallResponseFromJson(Map<String, dynamic> json) =>
    StartCallResponse(
      status: json['status'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : StartCallData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$StartCallResponseToJson(StartCallResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'data': instance.data,
    };

StartCallData _$StartCallDataFromJson(Map<String, dynamic> json) =>
    StartCallData(
      callId: (json['call_id'] as num?)?.toInt(),
      channelName: json['channel_name'] as String?,
      agoraToken: json['agora_token'] as String?,
      appId: json['app_id'] as String?,
      uid: (json['uid'] as num?)?.toInt(),
      maxMinutesAllowed: (json['max_minutes_allowed'] as num?)?.toInt(),
      isRecording: json['is_recording'] as bool?,
    );

Map<String, dynamic> _$StartCallDataToJson(StartCallData instance) =>
    <String, dynamic>{
      'call_id': instance.callId,
      'channel_name': instance.channelName,
      'agora_token': instance.agoraToken,
      'app_id': instance.appId,
      'uid': instance.uid,
      'max_minutes_allowed': instance.maxMinutesAllowed,
      'is_recording': instance.isRecording,
    };
