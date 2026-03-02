import 'package:json_annotation/json_annotation.dart';

part 'teachers_response.g.dart';

@JsonSerializable()
class TeachersResponse {
  final bool? status;
  final String? message;
  final TeachersData? data;

  TeachersResponse({this.status, this.message, this.data});

  factory TeachersResponse.fromJson(Map<String, dynamic> json) =>
      _$TeachersResponseFromJson(json);
}

@JsonSerializable()
class TeachersData {
  final List<TeacherModelPublic>? teachers;
  final Pagination? pagination;

  TeachersData({this.teachers, this.pagination});

  factory TeachersData.fromJson(Map<String, dynamic> json) =>
      _$TeachersDataFromJson(json);
}

@JsonSerializable()
class TeacherModelPublic {
  final int? id;
  @JsonKey(name: 'application_id')
  final int? applicationId;
  final String? name;
  @JsonKey(name: 'photo_url')
  final String? photoUrl;
  @JsonKey(name: 'is_online')
  final bool? isOnline;
  final String? qualification;
  final String? country;
  final List<String>? languages;
  final List<Specialty>? specialties;
  @JsonKey(name: 'experience_years')
  final int? experienceYears;
  final String? about;
  @JsonKey(name: 'profile_data')
  final ProfileData? profileData;
  @JsonKey(name: 'application_data')
  final ApplicationData? applicationData;

  TeacherModelPublic({
    this.id,
    this.applicationId,
    this.name,
    this.photoUrl,
    this.isOnline,
    this.qualification,
    this.country,
    this.languages,
    this.specialties,
    this.experienceYears,
    this.about,
    this.profileData,
    this.applicationData,
  });

  factory TeacherModelPublic.fromJson(Map<String, dynamic> json) =>
      _$TeacherModelPublicFromJson(json);
}

@JsonSerializable()
class ProfileData {
  final int? id;
  @JsonKey(name: 'user_id')
  final int? userId;
  @JsonKey(name: 'teacher_application_id')
  final int? teacherApplicationId;
  final int? minutes;
  final String? salary;
  @JsonKey(name: 'profile_photo_path')
  final String? profilePhotoPath;
  @JsonKey(name: 'is_online')
  final int? isOnline;

  ProfileData({
    this.id,
    this.userId,
    this.teacherApplicationId,
    this.minutes,
    this.salary,
    this.profilePhotoPath,
    this.isOnline,
  });

  factory ProfileData.fromJson(Map<String, dynamic> json) =>
      _$ProfileDataFromJson(json);
}

@JsonSerializable()
class ApplicationData {
  final int? id;
  @JsonKey(name: 'full_name')
  final String? fullName;
  final String? gender;
  final String? email;
  final String? phone;
  @JsonKey(name: 'origin_country')
  final String? originCountry;
  @JsonKey(name: 'residence_location')
  final String? residenceLocation;
  @JsonKey(name: 'qualification')
  final String? qualification;
  final List<String>? languages;
  @JsonKey(name: 'experience_years')
  final int? experienceYears;
  @JsonKey(name: 'work_hours')
  final int? workHours;
  @JsonKey(name: 'online_experience')
  final String? onlineExperience;
  @JsonKey(name: 'internet_quality')
  final String? internetQuality;
  @JsonKey(name: 'tech_skills')
  final String? techSkills;
  @JsonKey(name: 'ijazas_text')
  final String? ijazasText;
  final String? status;
  final List<Track>? tracks;

  ApplicationData({
    this.id,
    this.fullName,
    this.gender,
    this.email,
    this.phone,
    this.originCountry,
    this.residenceLocation,
    this.qualification,
    this.languages,
    this.experienceYears,
    this.workHours,
    this.onlineExperience,
    this.internetQuality,
    this.techSkills,
    this.ijazasText,
    this.status,
    this.tracks,
  });

  factory ApplicationData.fromJson(Map<String, dynamic> json) =>
      _$ApplicationDataFromJson(json);
}

@JsonSerializable()
class Track {
  final int? id;
  final String? name;
  final String? description;
  @JsonKey(name: 'target_group')
  final String? targetGroup;
  @JsonKey(name: 'marketing_value')
  final String? marketingValue;
  final String? status;

  Track({
    this.id,
    this.name,
    this.description,
    this.targetGroup,
    this.marketingValue,
    this.status,
  });

  factory Track.fromJson(Map<String, dynamic> json) => _$TrackFromJson(json);
}

@JsonSerializable()
class Specialty {
  final int? id;
  final String? name;

  Specialty({this.id, this.name});

  factory Specialty.fromJson(Map<String, dynamic> json) =>
      _$SpecialtyFromJson(json);
}

@JsonSerializable()
class Pagination {
  final int? total;
  final int? count;
  @JsonKey(name: 'per_page')
  final int? perPage;
  @JsonKey(name: 'current_page')
  final int? currentPage;
  @JsonKey(name: 'total_pages')
  final int? totalPages;
  @JsonKey(name: 'next_page_url')
  final String? nextPageUrl;
  @JsonKey(name: 'prev_page_url')
  final String? prevPageUrl;

  Pagination({
    this.total,
    this.count,
    this.perPage,
    this.currentPage,
    this.totalPages,
    this.nextPageUrl,
    this.prevPageUrl,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) =>
      _$PaginationFromJson(json);
}
