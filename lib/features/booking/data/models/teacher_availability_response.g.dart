// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'teacher_availability_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TeacherAvailabilityResponse _$TeacherAvailabilityResponseFromJson(
  Map<String, dynamic> json,
) => TeacherAvailabilityResponse(
  status: json['status'] as bool?,
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : AvailabilityData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$TeacherAvailabilityResponseToJson(
  TeacherAvailabilityResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'message': instance.message,
  'data': instance.data,
};

AvailabilityData _$AvailabilityDataFromJson(Map<String, dynamic> json) =>
    AvailabilityData(
      calendar: (json['calendar'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(
          k,
          (e as List<dynamic>)
              .map((e) => Slot.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      ),
      pagination: json['pagination'] == null
          ? null
          : AvailabilityPagination.fromJson(
              json['pagination'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$AvailabilityDataToJson(AvailabilityData instance) =>
    <String, dynamic>{
      'calendar': instance.calendar,
      'pagination': instance.pagination,
    };

Slot _$SlotFromJson(Map<String, dynamic> json) => Slot(
  id: (json['id'] as num?)?.toInt(),
  teacherId: (json['teacher_id'] as num?)?.toInt(),
  date: json['date'] as String?,
  startTime: json['start_time'] as String?,
  endTime: json['end_time'] as String?,
  isBooked: (json['is_booked'] as num?)?.toInt(),
);

Map<String, dynamic> _$SlotToJson(Slot instance) => <String, dynamic>{
  'id': instance.id,
  'teacher_id': instance.teacherId,
  'date': instance.date,
  'start_time': instance.startTime,
  'end_time': instance.endTime,
  'is_booked': instance.isBooked,
};

AvailabilityPagination _$AvailabilityPaginationFromJson(
  Map<String, dynamic> json,
) => AvailabilityPagination(
  total: (json['total'] as num?)?.toInt(),
  count: (json['count'] as num?)?.toInt(),
  perPage: (json['per_page'] as num?)?.toInt(),
  currentPage: (json['current_page'] as num?)?.toInt(),
  totalPages: (json['total_pages'] as num?)?.toInt(),
);

Map<String, dynamic> _$AvailabilityPaginationToJson(
  AvailabilityPagination instance,
) => <String, dynamic>{
  'total': instance.total,
  'count': instance.count,
  'per_page': instance.perPage,
  'current_page': instance.currentPage,
  'total_pages': instance.totalPages,
};
