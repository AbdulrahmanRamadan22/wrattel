import 'package:json_annotation/json_annotation.dart';

part 'send_otp_response.g.dart';

@JsonSerializable()
class SendOtpResponse {
  final bool status;
  final String message;

  @JsonKey(name: 'remaining_seconds')
  final int? remainingSeconds;

  const SendOtpResponse({
    required this.status,
    required this.message,
    this.remainingSeconds,
  });

  factory SendOtpResponse.fromJson(Map<String, dynamic> json) =>
      _$SendOtpResponseFromJson(json);
}