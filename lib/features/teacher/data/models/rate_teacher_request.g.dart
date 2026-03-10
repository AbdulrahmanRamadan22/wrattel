// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rate_teacher_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RateTeacherRequest _$RateTeacherRequestFromJson(Map<String, dynamic> json) =>
    RateTeacherRequest(
      teacherId: (json['teacher_id'] as num).toInt(),
      rating: (json['rating'] as num).toInt(),
      targetId: (json['target_id'] as num).toInt(),
      targetType: json['target_type'] as String,
      comment: json['comment'] as String?,
    );

Map<String, dynamic> _$RateTeacherRequestToJson(RateTeacherRequest instance) =>
    <String, dynamic>{
      'teacher_id': instance.teacherId,
      'rating': instance.rating,
      'target_id': instance.targetId,
      'target_type': instance.targetType,
      'comment': instance.comment,
    };
