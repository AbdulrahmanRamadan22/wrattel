import 'package:json_annotation/json_annotation.dart';
import 'package:wrattel/features/teacher/data/models/teachers_response.dart';

part 'teacher_profile_response.g.dart';

@JsonSerializable()
class TeacherProfileResponse {
  final bool? status;
  final String? message;
  final TeacherModelPublic? data;

  TeacherProfileResponse({this.status, this.message, this.data});

  factory TeacherProfileResponse.fromJson(Map<String, dynamic> json) =>
      _$TeacherProfileResponseFromJson(json);
}
