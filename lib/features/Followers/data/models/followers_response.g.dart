// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'followers_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FollowersResponse _$FollowersResponseFromJson(Map<String, dynamic> json) =>
    FollowersResponse(
      status: json['status'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : FollowersData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$FollowersResponseToJson(FollowersResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'data': instance.data,
    };

FollowersData _$FollowersDataFromJson(Map<String, dynamic> json) =>
    FollowersData(
      dependents: (json['dependents'] as List<dynamic>?)
          ?.map((e) => FollowerModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      stats: json['stats'] == null
          ? null
          : FollowersStats.fromJson(json['stats'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$FollowersDataToJson(FollowersData instance) =>
    <String, dynamic>{
      'dependents': instance.dependents,
      'stats': instance.stats,
    };

FollowersStats _$FollowersStatsFromJson(
  Map<String, dynamic> json,
) => FollowersStats(
  totalDependents: (json['total_dependents'] as num?)?.toInt(),
  totalSessionsThisMonth: (json['total_sessions_this_month'] as num?)?.toInt(),
  overallProgress: (json['overall_progress'] as num?)?.toInt(),
  parentAvailableMinutes: (json['parent_available_minutes'] as num?)?.toInt(),
);

Map<String, dynamic> _$FollowersStatsToJson(FollowersStats instance) =>
    <String, dynamic>{
      'total_dependents': instance.totalDependents,
      'total_sessions_this_month': instance.totalSessionsThisMonth,
      'overall_progress': instance.overallProgress,
      'parent_available_minutes': instance.parentAvailableMinutes,
    };

FollowerModel _$FollowerModelFromJson(Map<String, dynamic> json) =>
    FollowerModel(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      email: json['email'] as String?,
      age: (json['age'] as num?)?.toInt(),
      track: json['track'] as String?,
      gender: json['gender'] as String?,
      readingLevel: json['reading_level'] as String?,
      readingType: json['reading_type'] as String?,
      planName: json['plan_name'] as String?,
      sessionsThisMonth: (json['sessions_this_month'] as num?)?.toInt(),
      progressPercentage: json['progress_percentage'] as num?,
      nextSession: json['next_session'] as String?,
      dependentAvailableMinutes: (json['dependent_available_minutes'] as num?)
          ?.toInt(),
      hasReports: json['has_reports'] as bool?,
      profilePhotoPath: json['profile_photo_path'] as String?,
      phone: json['phone'] as String?,
      address: json['address'] as String?,
      qualification: json['qualification'] as String?,
      professionalStatus: json['professional_status'] as String?,
      birthDate: json['birth_date'] as String?,
      preferredTeacherLanguage: json['preferred_teacher_language'] as String?,
      memorizedAmount: json['memorized_amount'] as String?,
      teacherResponseSpeed: json['teacher_response_speed'] as String?,
      countryId: (json['country_id'] as num?)?.toInt(),
      avatar: json['avatar'] as String?,
      country: json['country'] == null
          ? null
          : FollowerCountry.fromJson(json['country'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$FollowerModelToJson(FollowerModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'age': instance.age,
      'track': instance.track,
      'gender': instance.gender,
      'reading_level': instance.readingLevel,
      'reading_type': instance.readingType,
      'plan_name': instance.planName,
      'sessions_this_month': instance.sessionsThisMonth,
      'progress_percentage': instance.progressPercentage,
      'next_session': instance.nextSession,
      'dependent_available_minutes': instance.dependentAvailableMinutes,
      'has_reports': instance.hasReports,
      'profile_photo_path': instance.profilePhotoPath,
      'phone': instance.phone,
      'address': instance.address,
      'qualification': instance.qualification,
      'professional_status': instance.professionalStatus,
      'birth_date': instance.birthDate,
      'preferred_teacher_language': instance.preferredTeacherLanguage,
      'memorized_amount': instance.memorizedAmount,
      'teacher_response_speed': instance.teacherResponseSpeed,
      'country_id': instance.countryId,
      'avatar': instance.avatar,
      'country': instance.country,
    };

FollowerCountry _$FollowerCountryFromJson(Map<String, dynamic> json) =>
    FollowerCountry(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      code: json['code'] as String?,
      currencyCode: json['currency_code'] as String?,
      currencyName: json['currency_name'] as String?,
      currencySymbol: json['currency_symbol'] as String?,
      paymobIntegrationId: (json['paymob_integration_id'] as num?)?.toInt(),
      rateToUsd: json['rate_to_usd'] as String?,
      phoneCode: json['phone_code'] as String?,
      status: (json['status'] as num?)?.toInt(),
      region: json['region'] as String?,
    );

Map<String, dynamic> _$FollowerCountryToJson(FollowerCountry instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'code': instance.code,
      'currency_code': instance.currencyCode,
      'currency_name': instance.currencyName,
      'currency_symbol': instance.currencySymbol,
      'paymob_integration_id': instance.paymobIntegrationId,
      'rate_to_usd': instance.rateToUsd,
      'phone_code': instance.phoneCode,
      'status': instance.status,
      'region': instance.region,
    };
