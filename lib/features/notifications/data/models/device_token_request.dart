import 'package:json_annotation/json_annotation.dart';

part 'device_token_request.g.dart';

@JsonSerializable(createFactory: false)
class RegisterDeviceRequest {
  final String token;
  final String platform;
  @JsonKey(name: 'app_type')
  final String appType;
  @JsonKey(name: 'device_id')
  final String deviceId;
  @JsonKey(name: 'device_name')
  final String deviceName;
  final String locale;

  const RegisterDeviceRequest({
    required this.token,
    required this.platform,
    this.appType = 'student',
    required this.deviceId,
    required this.deviceName,
    required this.locale,
  });

  Map<String, dynamic> toJson() => _$RegisterDeviceRequestToJson(this);
}

@JsonSerializable(createFactory: false)
class UnregisterDeviceRequest {
  final String token;

  const UnregisterDeviceRequest({required this.token});

  Map<String, dynamic> toJson() => _$UnregisterDeviceRequestToJson(this);
}
