import 'package:json_annotation/json_annotation.dart';

part 'followers_response.g.dart';

@JsonSerializable()
class FollowersResponse {
  final bool? status;
  final String? message;
  final FollowersData? data;

  const FollowersResponse({this.status, this.message, this.data});

  factory FollowersResponse.fromJson(Map<String, dynamic> json) =>
      _$FollowersResponseFromJson(json);

  Map<String, dynamic> toJson() => _$FollowersResponseToJson(this);
}

@JsonSerializable()
class FollowersData {
  final List<FollowerModel>? dependents;
  final FollowersStats? stats;

  const FollowersData({this.dependents, this.stats});

  factory FollowersData.fromJson(Map<String, dynamic> json) =>
      _$FollowersDataFromJson(json);

  Map<String, dynamic> toJson() => _$FollowersDataToJson(this);
}

@JsonSerializable()
class FollowersStats {
  @JsonKey(name: 'total_dependents')
  final int? totalDependents;
  @JsonKey(name: 'total_sessions_this_month')
  final int? totalSessionsThisMonth;
  @JsonKey(name: 'overall_progress')
  final int? overallProgress;
  @JsonKey(name: 'parent_available_minutes')
  final int? parentAvailableMinutes;

  const FollowersStats({
    this.totalDependents,
    this.totalSessionsThisMonth,
    this.overallProgress,
    this.parentAvailableMinutes,
  });

  factory FollowersStats.fromJson(Map<String, dynamic> json) =>
      _$FollowersStatsFromJson(json);

  Map<String, dynamic> toJson() => _$FollowersStatsToJson(this);
}

@JsonSerializable()
class FollowerModel {
  final int? id;
  final String? name;
  final String? email;
  final int? age;
  final String? track;
  final String? gender;
  @JsonKey(name: 'reading_level')
  final String? readingLevel;
  @JsonKey(name: 'reading_type')
  final String? readingType;
  @JsonKey(name: 'plan_name')
  final String? planName;
  @JsonKey(name: 'sessions_this_month')
  final int? sessionsThisMonth;
  @JsonKey(name: 'progress_percentage')
  final num? progressPercentage;
  @JsonKey(name: 'next_session')
  final String? nextSession;
  @JsonKey(name: 'dependent_available_minutes')
  final int? dependentAvailableMinutes;
  @JsonKey(name: 'has_reports')
  final bool? hasReports;
  @JsonKey(name: 'profile_photo_path')
  final String? profilePhotoPath;
  final String? phone;
  final String? address;
  final String? qualification;
  @JsonKey(name: 'professional_status')
  final String? professionalStatus;
  @JsonKey(name: 'birth_date')
  final String? birthDate;
  @JsonKey(name: 'preferred_teacher_language')
  final String? preferredTeacherLanguage;
  @JsonKey(name: 'memorized_amount')
  final String? memorizedAmount;
  @JsonKey(name: 'teacher_response_speed')
  final String? teacherResponseSpeed;
  @JsonKey(name: 'country_id')
  final int? countryId;
  final String? avatar;
  final FollowerCountry? country;

  const FollowerModel({
    this.id,
    this.name,
    this.email,
    this.age,
    this.track,
    this.gender,
    this.readingLevel,
    this.readingType,
    this.planName,
    this.sessionsThisMonth,
    this.progressPercentage,
    this.nextSession,
    this.dependentAvailableMinutes,
    this.hasReports,
    this.profilePhotoPath,
    this.phone,
    this.address,
    this.qualification,
    this.professionalStatus,
    this.birthDate,
    this.preferredTeacherLanguage,
    this.memorizedAmount,
    this.teacherResponseSpeed,
    this.countryId,
    this.avatar,
    this.country,
  });

  factory FollowerModel.fromJson(Map<String, dynamic> json) =>
      _$FollowerModelFromJson(json);

  Map<String, dynamic> toJson() => _$FollowerModelToJson(this);
}

@JsonSerializable()
class FollowerCountry {
  final int? id;
  final String? name;
  final String? code;
  @JsonKey(name: 'currency_code')
  final String? currencyCode;
  @JsonKey(name: 'currency_name')
  final String? currencyName;
  @JsonKey(name: 'currency_symbol')
  final String? currencySymbol;
  @JsonKey(name: 'paymob_integration_id')
  final int? paymobIntegrationId;
  @JsonKey(name: 'rate_to_usd')
  final String? rateToUsd;
  @JsonKey(name: 'phone_code')
  final String? phoneCode;
  final int? status;
  final String? region;

  const FollowerCountry({
    this.id,
    this.name,
    this.code,
    this.currencyCode,
    this.currencyName,
    this.currencySymbol,
    this.paymobIntegrationId,
    this.rateToUsd,
    this.phoneCode,
    this.status,
    this.region,
  });

  factory FollowerCountry.fromJson(Map<String, dynamic> json) =>
      _$FollowerCountryFromJson(json);

  Map<String, dynamic> toJson() => _$FollowerCountryToJson(this);
}
