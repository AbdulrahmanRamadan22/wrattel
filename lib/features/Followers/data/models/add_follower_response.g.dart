// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_follower_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AddFollowerResponse _$AddFollowerResponseFromJson(Map<String, dynamic> json) =>
    AddFollowerResponse(
      success: json['success'] as bool?,
      message: json['message'] as String?,
    );

Map<String, dynamic> _$AddFollowerResponseToJson(
  AddFollowerResponse instance,
) => <String, dynamic>{
  'success': instance.success,
  'message': instance.message,
};
