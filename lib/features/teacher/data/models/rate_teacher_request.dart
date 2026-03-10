import 'package:json_annotation/json_annotation.dart';

part 'rate_teacher_request.g.dart';

@JsonSerializable()
class RateTeacherRequest {
  @JsonKey(name: 'teacher_id')
  final int teacherId;
  final int rating;
  @JsonKey(name: 'target_id')
  final int targetId;
  @JsonKey(name: 'target_type')
  final String targetType;
  final String? comment;

  RateTeacherRequest({
    required this.teacherId,
    required this.rating,
    required this.targetId,
    required this.targetType,
    this.comment,
  });

  Map<String, dynamic> toJson() => _$RateTeacherRequestToJson(this);

  factory RateTeacherRequest.fromJson(Map<String, dynamic> json) =>
      _$RateTeacherRequestFromJson(json);
}
