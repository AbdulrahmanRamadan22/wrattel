// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_token_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Map<String, dynamic> _$RegisterDeviceRequestToJson(
  RegisterDeviceRequest instance,
) => <String, dynamic>{
  'token': instance.token,
  'platform': instance.platform,
  'app_type': instance.appType,
  'device_id': instance.deviceId,
  'device_name': instance.deviceName,
  'locale': instance.locale,
};

Map<String, dynamic> _$UnregisterDeviceRequestToJson(
  UnregisterDeviceRequest instance,
) => <String, dynamic>{'token': instance.token};
