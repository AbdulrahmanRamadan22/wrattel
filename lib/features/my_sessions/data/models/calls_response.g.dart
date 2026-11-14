// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calls_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CallsResponse _$CallsResponseFromJson(Map<String, dynamic> json) =>
    CallsResponse(
      status: json['status'] as bool?,
      data: json['data'] == null
          ? null
          : CallsData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CallsResponseToJson(CallsResponse instance) =>
    <String, dynamic>{'status': instance.status, 'data': instance.data};

CallsData _$CallsDataFromJson(Map<String, dynamic> json) => CallsData(
  currentPage: (json['current_page'] as num?)?.toInt(),
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => CallModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  firstPageUrl: json['first_page_url'] as String?,
  from: (json['from'] as num?)?.toInt(),
  lastPage: (json['last_page'] as num?)?.toInt(),
  lastPageUrl: json['last_page_url'] as String?,
  links: (json['links'] as List<dynamic>?)
      ?.map((e) => PaginationLink.fromJson(e as Map<String, dynamic>))
      .toList(),
  nextPageUrl: json['next_page_url'] as String?,
  path: json['path'] as String?,
  perPage: (json['per_page'] as num?)?.toInt(),
  prevPageUrl: json['prev_page_url'] as String?,
  to: (json['to'] as num?)?.toInt(),
  total: (json['total'] as num?)?.toInt(),
);

Map<String, dynamic> _$CallsDataToJson(CallsData instance) => <String, dynamic>{
  'current_page': instance.currentPage,
  'data': instance.data,
  'first_page_url': instance.firstPageUrl,
  'from': instance.from,
  'last_page': instance.lastPage,
  'last_page_url': instance.lastPageUrl,
  'links': instance.links,
  'next_page_url': instance.nextPageUrl,
  'path': instance.path,
  'per_page': instance.perPage,
  'prev_page_url': instance.prevPageUrl,
  'to': instance.to,
  'total': instance.total,
};

CallModel _$CallModelFromJson(Map<String, dynamic> json) => CallModel(
  id: (json['id'] as num?)?.toInt(),
  teacherName: json['teacher_name'] as String?,
  teacherId: (json['teacher_id'] as num?)?.toInt(),
  status: json['status'] as String?,
  durationMinutes: (json['duration_minutes'] as num?)?.toInt(),
  startedAt: json['started_at'] as String?,
  createdAt: json['created_at'] as String?,
  recordingUrl: json['recording_url'] as String?,
  isRated: json['is_rated'] as bool?,
  ratingStars: (json['rating_stars'] as num?)?.toInt(),
  isReported: json['is_reported'] as bool?,
);

Map<String, dynamic> _$CallModelToJson(CallModel instance) => <String, dynamic>{
  'id': instance.id,
  'teacher_name': instance.teacherName,
  'teacher_id': instance.teacherId,
  'status': instance.status,
  'duration_minutes': instance.durationMinutes,
  'started_at': instance.startedAt,
  'created_at': instance.createdAt,
  'recording_url': instance.recordingUrl,
  'is_rated': instance.isRated,
  'rating_stars': instance.ratingStars,
  'is_reported': instance.isReported,
};

PaginationLink _$PaginationLinkFromJson(Map<String, dynamic> json) =>
    PaginationLink(
      url: json['url'] as String?,
      label: json['label'] as String?,
      page: (json['page'] as num?)?.toInt(),
      active: json['active'] as bool?,
    );

Map<String, dynamic> _$PaginationLinkToJson(PaginationLink instance) =>
    <String, dynamic>{
      'url': instance.url,
      'label': instance.label,
      'page': instance.page,
      'active': instance.active,
    };
