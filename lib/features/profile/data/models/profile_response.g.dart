// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfileResponse _$ProfileResponseFromJson(Map<String, dynamic> json) =>
    ProfileResponse(
      status: json['status'] as bool,
      data: ProfileData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$ProfileResponseToJson(ProfileResponse instance) =>
    <String, dynamic>{'status': instance.status, 'data': instance.data};

ProfileData _$ProfileDataFromJson(Map<String, dynamic> json) => ProfileData(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  email: json['email'] as String,
  emailVerifiedAt: json['email_verified_at'] as String?,
  role: json['role'] as String,
  birthDate: json['birth_date'] as String?,
  createdAt: json['created_at'] as String,
  updatedAt: json['updated_at'] as String,
  statistics: Statistics.fromJson(json['statistics'] as Map<String, dynamic>),
  student: StudentProfile.fromJson(json['student'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ProfileDataToJson(ProfileData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'email_verified_at': instance.emailVerifiedAt,
      'role': instance.role,
      'birth_date': instance.birthDate,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
      'statistics': instance.statistics,
      'student': instance.student,
    };

Statistics _$StatisticsFromJson(Map<String, dynamic> json) => Statistics(
  callsCount: (json['calls_count'] as num).toInt(),
  slotsCount: (json['slots_count'] as num).toInt(),
  sessionsCount: (json['sessions_count'] as num).toInt(),
  learningStats: LearningStats.fromJson(
    json['learning_stats'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$StatisticsToJson(Statistics instance) =>
    <String, dynamic>{
      'calls_count': instance.callsCount,
      'slots_count': instance.slotsCount,
      'sessions_count': instance.sessionsCount,
      'learning_stats': instance.learningStats,
    };

LearningStats _$LearningStatsFromJson(Map<String, dynamic> json) =>
    LearningStats(
      totalMinutes: (json['total_minutes'] as num).toInt(),
      hours: (json['hours'] as num).toInt(),
      minutes: (json['minutes'] as num).toInt(),
      formatted: json['formatted'] as String,
    );

Map<String, dynamic> _$LearningStatsToJson(LearningStats instance) =>
    <String, dynamic>{
      'total_minutes': instance.totalMinutes,
      'hours': instance.hours,
      'minutes': instance.minutes,
      'formatted': instance.formatted,
    };

StudentProfile _$StudentProfileFromJson(Map<String, dynamic> json) =>
    StudentProfile(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num).toInt(),
      countryId: (json['country_id'] as num?)?.toInt(),
      phone: json['phone'] as String,
      address: json['address'] as String?,
      qualification: json['qualification'] as String?,
      professionalStatus: json['professional_status'] as String?,
      gender: json['gender'] as String?,
      profilePhotoPath: json['profile_photo_path'] as String?,
      age: json['age_group'] as String?,
      birthDate: json['birth_date'] as String?,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
      readingLevel: json['reading_level'] as String?,
      preferredTeacherLanguage: json['preferred_teacher_language'] as String?,
      readingTrack: json['reading_track'] as String?,
      memorizedAmount: json['memorized_amount'] as String?,
      planName: json['plan_name'] as String?,
      readingType: json['reading_type'] as String?,
      teacherResponseSpeed: json['teacher_response_speed'] as String?,
      profilePhotoUrl: json['profile_photo_url'] as String?,
      country: json['country'] == null
          ? null
          : Country.fromJson(json['country'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$StudentProfileToJson(StudentProfile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'country_id': instance.countryId,
      'phone': instance.phone,
      'address': instance.address,
      'qualification': instance.qualification,
      'professional_status': instance.professionalStatus,
      'gender': instance.gender,
      'profile_photo_path': instance.profilePhotoPath,
      'age_group': instance.age,
      'birth_date': instance.birthDate,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
      'reading_level': instance.readingLevel,
      'preferred_teacher_language': instance.preferredTeacherLanguage,
      'reading_track': instance.readingTrack,
      'memorized_amount': instance.memorizedAmount,
      'plan_name': instance.planName,
      'reading_type': instance.readingType,
      'teacher_response_speed': instance.teacherResponseSpeed,
      'profile_photo_url': instance.profilePhotoUrl,
      'country': instance.country,
    };

Country _$CountryFromJson(Map<String, dynamic> json) => Country(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  code: json['code'] as String,
  currencyCode: json['currency_code'] as String,
  currencyName: json['currency_name'] as String,
  currencySymbol: json['currency_symbol'] as String,
  phoneCode: json['phone_code'] as String,
);

Map<String, dynamic> _$CountryToJson(Country instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'code': instance.code,
  'currency_code': instance.currencyCode,
  'currency_name': instance.currencyName,
  'currency_symbol': instance.currencySymbol,
  'phone_code': instance.phoneCode,
};
