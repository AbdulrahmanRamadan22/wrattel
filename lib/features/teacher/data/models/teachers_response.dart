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
  @JsonKey(name: 'is_favorite')
  final bool? isFavorite;
  final num? rating;
  @JsonKey(name: 'reviews_count')
  final int? reviewsCount;
  @JsonKey(name: 'students_count')
  final int? studentsCount;
  @JsonKey(name: 'calls_count')
  final int? callsCount;
  @JsonKey(name: 'slots_count')
  final int? slotsCount;
  @JsonKey(name: 'sessions_count')
  final int? sessionsCount;
  final String? qualification;
  final String? country;
  final List<String>? languages;
  final List<Specialty>? specialties;
  @JsonKey(name: 'experience_years')
  final int? experienceYears;
  final String? about;
  final String? gender;
  final String? email;
  final String? phone;
  @JsonKey(name: 'residence_location')
  final String? residenceLocation;
  @JsonKey(name: 'work_hours')
  final int? workHours;
  @JsonKey(name: 'online_experience')
  final String? onlineExperience;
  @JsonKey(name: 'internet_quality')
  final String? internetQuality;
  @JsonKey(name: 'tech_skills')
  final String? techSkills;
  @JsonKey(name: 'cv_pdf_url')
  final String? cvPdfUrl;
  @JsonKey(name: 'application_status')
  final String? applicationStatus;
  @JsonKey(name: 'ijazas_text')
  final String? ijazasText;
  @JsonKey(name: 'user_data')
  final UserData? userData;
  @JsonKey(name: 'profile_data')
  final ProfileData? profileData;
  @JsonKey(name: 'application_data')
  final ApplicationData? applicationData;
  @JsonKey(name: 'reviews_details')
  final List<ReviewDetail>? reviewsDetails;
  final List<Track>? tracks;

  TeacherModelPublic({
    this.id,
    this.applicationId,
    this.name,
    this.photoUrl,
    this.isOnline,
    this.isFavorite,
    this.rating,
    this.reviewsCount,
    this.studentsCount,
    this.callsCount,
    this.slotsCount,
    this.sessionsCount,
    this.qualification,
    this.country,
    this.languages,
    this.specialties,
    this.experienceYears,
    this.about,
    this.gender,
    this.email,
    this.phone,
    this.residenceLocation,
    this.workHours,
    this.onlineExperience,
    this.internetQuality,
    this.techSkills,
    this.cvPdfUrl,
    this.applicationStatus,
    this.ijazasText,
    this.userData,
    this.profileData,
    this.applicationData,
    this.reviewsDetails,
    this.tracks,
  });

  TeacherModelPublic copyWith({
    int? id,
    int? applicationId,
    String? name,
    String? photoUrl,
    bool? isOnline,
    bool? isFavorite,
    num? rating,
    int? reviewsCount,
    int? studentsCount,
    int? callsCount,
    int? slotsCount,
    int? sessionsCount,
    String? qualification,
    String? country,
    List<String>? languages,
    List<Specialty>? specialties,
    int? experienceYears,
    String? about,
    String? gender,
    String? email,
    String? phone,
    String? residenceLocation,
    int? workHours,
    String? onlineExperience,
    String? internetQuality,
    String? techSkills,
    String? cvPdfUrl,
    String? applicationStatus,
    String? ijazasText,
    UserData? userData,
    ProfileData? profileData,
    ApplicationData? applicationData,
    List<ReviewDetail>? reviewsDetails,
    List<Track>? tracks,
  }) {
    return TeacherModelPublic(
      id: id ?? this.id,
      applicationId: applicationId ?? this.applicationId,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      isOnline: isOnline ?? this.isOnline,
      isFavorite: isFavorite ?? this.isFavorite,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      studentsCount: studentsCount ?? this.studentsCount,
      callsCount: callsCount ?? this.callsCount,
      slotsCount: slotsCount ?? this.slotsCount,
      sessionsCount: sessionsCount ?? this.sessionsCount,
      qualification: qualification ?? this.qualification,
      country: country ?? this.country,
      languages: languages ?? this.languages,
      specialties: specialties ?? this.specialties,
      experienceYears: experienceYears ?? this.experienceYears,
      about: about ?? this.about,
      gender: gender ?? this.gender,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      residenceLocation: residenceLocation ?? this.residenceLocation,
      workHours: workHours ?? this.workHours,
      onlineExperience: onlineExperience ?? this.onlineExperience,
      internetQuality: internetQuality ?? this.internetQuality,
      techSkills: techSkills ?? this.techSkills,
      cvPdfUrl: cvPdfUrl ?? this.cvPdfUrl,
      applicationStatus: applicationStatus ?? this.applicationStatus,
      ijazasText: ijazasText ?? this.ijazasText,
      userData: userData ?? this.userData,
      profileData: profileData ?? this.profileData,
      applicationData: applicationData ?? this.applicationData,
      reviewsDetails: reviewsDetails ?? this.reviewsDetails,
      tracks: tracks ?? this.tracks,
    );
  }

  factory TeacherModelPublic.fromJson(Map<String, dynamic> json) =>
      _$TeacherModelPublicFromJson(json);
}

@JsonSerializable()
class UserData {
  final int? id;
  final String? name;
  final String? email;
  @JsonKey(name: 'email_verified_at')
  final String? emailVerifiedAt;
  final String? role;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  UserData({
    this.id,
    this.name,
    this.email,
    this.emailVerifiedAt,
    this.role,
    this.createdAt,
    this.updatedAt,
  });

  factory UserData.fromJson(Map<String, dynamic> json) =>
      _$UserDataFromJson(json);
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
  @JsonKey(name: 'is_online')
  final int? isOnline;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;
  @JsonKey(name: 'category_id')
  final int? categoryId;
  final String? balance;
  @JsonKey(name: 'ratings_avg_rating')
  final dynamic ratingsAvgRating;
  @JsonKey(name: 'ratings_count')
  final int? ratingsCount;
  @JsonKey(name: 'average_rating')
  final num? averageRating;
  @JsonKey(name: 'profile_photo_path')
  final String? profilePhotoPath;
  final List<Rating>? ratings;
  final UserData? user;

  /// هل المعلم متاح الآن؟ (يرجع true إذا كانت القيمة 1)
  bool get isOnlineBool => isOnline == 1;

  ProfileData({
    this.id,
    this.userId,
    this.teacherApplicationId,
    this.minutes,
    this.salary,
    this.isOnline,
    this.createdAt,
    this.updatedAt,
    this.categoryId,
    this.balance,
    this.ratingsAvgRating,
    this.ratingsCount,
    this.averageRating,
    this.profilePhotoPath,
    this.ratings,
    this.user,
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
  @JsonKey(name: 'video_path')
  final String? videoPath;
  @JsonKey(name: 'photo_path')
  final String? photoPath;
  @JsonKey(name: 'user_id')
  final int? userId;
  final String? status;
  final List<Track>? tracks;

  ApplicationData({
    this.id,
    this.userId,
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
    this.videoPath,
    this.photoPath,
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

@JsonSerializable()
class ReviewDetail {
  final int? id;
  @JsonKey(name: 'student_name')
  final String? studentName;
  final num? rating;
  final String? comment;
  final String? date;

  ReviewDetail({
    this.id,
    this.studentName,
    this.rating,
    this.comment,
    this.date,
  });

  factory ReviewDetail.fromJson(Map<String, dynamic> json) =>
      _$ReviewDetailFromJson(json);
}

@JsonSerializable()
class Rating {
  final int? id;
  @JsonKey(name: 'user_id')
  final int? userId;
  @JsonKey(name: 'teacher_id')
  final int? teacherId;
  final num? rating;
  final String? comment;
  @JsonKey(name: 'rateable_type')
  final String? rateableType;
  @JsonKey(name: 'rateable_id')
  final int? rateableId;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'updated_at')
  final String? updatedAt;
  final UserData? user;

  Rating({
    this.id,
    this.userId,
    this.teacherId,
    this.rating,
    this.comment,
    this.rateableType,
    this.rateableId,
    this.createdAt,
    this.updatedAt,
    this.user,
  });

  factory Rating.fromJson(Map<String, dynamic> json) => _$RatingFromJson(json);
}
