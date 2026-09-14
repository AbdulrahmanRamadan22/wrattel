import 'package:json_annotation/json_annotation.dart';

part 'profile_response.g.dart';

@JsonSerializable()
class ProfileResponse {
  final bool status;
  final ProfileData data;

  const ProfileResponse({
    required this.status,
    required this.data,
  });

  factory ProfileResponse.fromJson(Map<String, dynamic> json) =>
      _$ProfileResponseFromJson(json);
}

@JsonSerializable()
class ProfileData {
  final int id;
  final String name;
  final String email;
  @JsonKey(name: 'email_verified_at')
  final String? emailVerifiedAt;
  final String role;
  @JsonKey(name: 'birth_date')
  final String? birthDate;
  @JsonKey(name: 'created_at')
  final String createdAt;
  @JsonKey(name: 'updated_at')
  final String updatedAt;
  final Statistics statistics;
  final StudentProfile student;

  const ProfileData({
    required this.id,
    required this.name,
    required this.email,
    this.emailVerifiedAt,
    required this.role,
    this.birthDate,
    required this.createdAt,
    required this.updatedAt,
    required this.statistics,
    required this.student,
  });

  factory ProfileData.fromJson(Map<String, dynamic> json) =>
      _$ProfileDataFromJson(json);
}

@JsonSerializable()
class Statistics {
  @JsonKey(name: 'calls_count')
  final int callsCount;
  @JsonKey(name: 'slots_count')
  final int slotsCount;
  @JsonKey(name: 'sessions_count')
  final int sessionsCount;
  @JsonKey(name: 'learning_stats')
  final LearningStats learningStats;

  const Statistics({
    required this.callsCount,
    required this.slotsCount,
    required this.sessionsCount,
    required this.learningStats,
  });

  factory Statistics.fromJson(Map<String, dynamic> json) =>
      _$StatisticsFromJson(json);
}

@JsonSerializable()
class LearningStats {
  @JsonKey(name: 'total_minutes')
  final int totalMinutes;
  final int hours;
  final int minutes;
  final String formatted;

  const LearningStats({
    required this.totalMinutes,
    required this.hours,
    required this.minutes,
    required this.formatted,
  });

  factory LearningStats.fromJson(Map<String, dynamic> json) =>
      _$LearningStatsFromJson(json);
}

@JsonSerializable()
class StudentProfile {
  final int id;
  @JsonKey(name: 'user_id')
  final int userId;
  @JsonKey(name: 'country_id')
  final int? countryId;
  final String phone;
  final String? address;
  final String? qualification;
  @JsonKey(name: 'professional_status')
  final String? professionalStatus;
  final String? gender;
  @JsonKey(name: 'profile_photo_path')
  final String? profilePhotoPath;
  @JsonKey(name: 'age_group')
  final String? age;
  @JsonKey(name: 'birth_date')
  final String? birthDate;
  @JsonKey(name: 'created_at')
  final String createdAt;
  @JsonKey(name: 'updated_at')
  final String updatedAt;
  @JsonKey(name: 'reading_level')
  final String? readingLevel;
  @JsonKey(name: 'preferred_teacher_language')
  final String? preferredTeacherLanguage;
  @JsonKey(name: 'reading_track')
  final String? readingTrack;
  @JsonKey(name: 'memorized_amount')
  final String? memorizedAmount;
  @JsonKey(name: 'plan_name')
  final String? planName;
  @JsonKey(name: 'reading_type')
  final String? readingType;
  @JsonKey(name: 'teacher_response_speed')
  final String? teacherResponseSpeed;
  @JsonKey(name: 'profile_photo_url')
  final String? profilePhotoUrl;
  final Country? country;

  StudentProfile copyWith({
    int? id,
    int? userId,
    int? countryId,
    String? phone,
    String? address,
    String? qualification,
    String? professionalStatus,
    String? gender,
    String? profilePhotoPath,
    String? age,
    String? birthDate,
    String? createdAt,
    String? updatedAt,
    String? readingLevel,
    String? preferredTeacherLanguage,
    String? readingTrack,
    String? memorizedAmount,
    String? planName,
    String? readingType,
    String? teacherResponseSpeed,
    String? profilePhotoUrl,
    Country? country,
  }) {
    return StudentProfile(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      countryId: countryId ?? this.countryId,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      qualification: qualification ?? this.qualification,
      professionalStatus: professionalStatus ?? this.professionalStatus,
      gender: gender ?? this.gender,
      profilePhotoPath: profilePhotoPath ?? this.profilePhotoPath,
      age: age ?? this.age,
      birthDate: birthDate ?? this.birthDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      readingLevel: readingLevel ?? this.readingLevel,
      preferredTeacherLanguage: preferredTeacherLanguage ?? this.preferredTeacherLanguage,
      readingTrack: readingTrack ?? this.readingTrack,
      memorizedAmount: memorizedAmount ?? this.memorizedAmount,
      planName: planName ?? this.planName,
      readingType: readingType ?? this.readingType,
      teacherResponseSpeed: teacherResponseSpeed ?? this.teacherResponseSpeed,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      country: country ?? this.country,
    );
  }

  const StudentProfile({
    required this.id,
    required this.userId,
    this.countryId,
    required this.phone,
    this.address,
    this.qualification,
    this.professionalStatus,
    this.gender,
    this.profilePhotoPath,
    this.age,
    this.birthDate,
    required this.createdAt,
    required this.updatedAt,
    this.readingLevel,
    this.preferredTeacherLanguage,
    this.readingTrack,
    this.memorizedAmount,
    this.planName,
    this.readingType,
    this.teacherResponseSpeed,
    this.profilePhotoUrl,
    this.country,
  });

  factory StudentProfile.fromJson(Map<String, dynamic> json) =>
      _$StudentProfileFromJson(json);
}

@JsonSerializable()
class Country {
  final int id;
  final String name;
  final String code;
  @JsonKey(name: 'currency_code')
  final String currencyCode;
  @JsonKey(name: 'currency_name')
  final String currencyName;
  @JsonKey(name: 'currency_symbol')
  final String currencySymbol;
  @JsonKey(name: 'phone_code')
  final String phoneCode;

  const Country({
    required this.id,
    required this.name,
    required this.code,
    required this.currencyCode,
    required this.currencyName,
    required this.currencySymbol,
    required this.phoneCode,
  });

  Country copyWith({
    int? id,
    String? name,
    String? code,
    String? currencyCode,
    String? currencyName,
    String? currencySymbol,
    String? phoneCode,
  }) {
    return Country(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      currencyCode: currencyCode ?? this.currencyCode,
      currencyName: currencyName ?? this.currencyName,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      phoneCode: phoneCode ?? this.phoneCode,
    );
  }

  factory Country.fromJson(Map<String, dynamic> json) =>
      _$CountryFromJson(json);
}
