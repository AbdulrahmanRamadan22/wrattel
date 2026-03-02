// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'join_call_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JoinCallResponse _$JoinCallResponseFromJson(Map<String, dynamic> json) =>
    JoinCallResponse(
      status: json['status'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : JoinCallData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$JoinCallResponseToJson(JoinCallResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'data': instance.data,
    };

JoinCallData _$JoinCallDataFromJson(Map<String, dynamic> json) => JoinCallData(
  callSessionId: (json['call_session_id'] as num?)?.toInt(),
  channelName: json['channel_name'] as String?,
  agoraToken: json['agora_token'] as String?,
  appId: json['app_id'] as String?,
  uid: (json['uid'] as num?)?.toInt(),
);

Map<String, dynamic> _$JoinCallDataToJson(JoinCallData instance) =>
    <String, dynamic>{
      'call_session_id': instance.callSessionId,
      'channel_name': instance.channelName,
      'agora_token': instance.agoraToken,
      'app_id': instance.appId,
      'uid': instance.uid,
    };
