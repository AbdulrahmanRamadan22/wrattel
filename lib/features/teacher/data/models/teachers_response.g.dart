// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'teachers_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TeachersResponse _$TeachersResponseFromJson(Map<String, dynamic> json) =>
    TeachersResponse(
      status: json['status'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : TeachersData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$TeachersResponseToJson(TeachersResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'data': instance.data,
    };

TeachersData _$TeachersDataFromJson(Map<String, dynamic> json) => TeachersData(
  teachers: (json['teachers'] as List<dynamic>?)
      ?.map((e) => TeacherModelPublic.fromJson(e as Map<String, dynamic>))
      .toList(),
  pagination: json['pagination'] == null
      ? null
      : Pagination.fromJson(json['pagination'] as Map<String, dynamic>),
);

Map<String, dynamic> _$TeachersDataToJson(TeachersData instance) =>
    <String, dynamic>{
      'teachers': instance.teachers,
      'pagination': instance.pagination,
    };

TeacherModelPublic _$TeacherModelPublicFromJson(Map<String, dynamic> json) =>
    TeacherModelPublic(
      id: (json['id'] as num?)?.toInt(),
      applicationId: (json['application_id'] as num?)?.toInt(),
      name: json['name'] as String?,
      photoUrl: json['photo_url'] as String?,
      isOnline: json['is_online'] as bool?,
      qualification: json['qualification'] as String?,
      country: json['country'] as String?,
      languages: (json['languages'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      specialties: (json['specialties'] as List<dynamic>?)
          ?.map((e) => Specialty.fromJson(e as Map<String, dynamic>))
          .toList(),
      experienceYears: (json['experience_years'] as num?)?.toInt(),
      about: json['about'] as String?,
    );

Map<String, dynamic> _$TeacherModelPublicToJson(TeacherModelPublic instance) =>
    <String, dynamic>{
      'id': instance.id,
      'application_id': instance.applicationId,
      'name': instance.name,
      'photo_url': instance.photoUrl,
      'is_online': instance.isOnline,
      'qualification': instance.qualification,
      'country': instance.country,
      'languages': instance.languages,
      'specialties': instance.specialties,
      'experience_years': instance.experienceYears,
      'about': instance.about,
    };

Specialty _$SpecialtyFromJson(Map<String, dynamic> json) =>
    Specialty(id: (json['id'] as num?)?.toInt(), name: json['name'] as String?);

Map<String, dynamic> _$SpecialtyToJson(Specialty instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
};

Pagination _$PaginationFromJson(Map<String, dynamic> json) => Pagination(
  total: (json['total'] as num?)?.toInt(),
  count: (json['count'] as num?)?.toInt(),
  perPage: (json['per_page'] as num?)?.toInt(),
  currentPage: (json['current_page'] as num?)?.toInt(),
  totalPages: (json['total_pages'] as num?)?.toInt(),
  nextPageUrl: json['next_page_url'] as String?,
  prevPageUrl: json['prev_page_url'] as String?,
);

Map<String, dynamic> _$PaginationToJson(Pagination instance) =>
    <String, dynamic>{
      'total': instance.total,
      'count': instance.count,
      'per_page': instance.perPage,
      'current_page': instance.currentPage,
      'total_pages': instance.totalPages,
      'next_page_url': instance.nextPageUrl,
      'prev_page_url': instance.prevPageUrl,
    };
