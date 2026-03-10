import 'package:json_annotation/json_annotation.dart';

part 'rate_teacher_response.g.dart';

@JsonSerializable()
class RateTeacherResponse {
  final bool? status;
  final String? message;

  RateTeacherResponse({this.status, this.message});

  factory RateTeacherResponse.fromJson(Map<String, dynamic> json) =>
      _$RateTeacherResponseFromJson(json);
}
