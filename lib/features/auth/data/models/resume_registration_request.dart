import 'package:json_annotation/json_annotation.dart';

part 'resume_registration_request.g.dart';

@JsonSerializable()
class ResumeRegistrationRequest {
  final String email;

  @JsonKey(name: 'registration_token')
  final String registrationToken;

  const ResumeRegistrationRequest({
    required this.email,
    required this.registrationToken,
  });

  Map<String, dynamic> toJson() => _$ResumeRegistrationRequestToJson(this);
}
