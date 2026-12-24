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
      isFavorite: json['is_favorite'] as bool?,
      rating: json['rating'] as num?,
      reviewsCount: (json['reviews_count'] as num?)?.toInt(),
      studentsCount: (json['students_count'] as num?)?.toInt(),
      callsCount: (json['calls_count'] as num?)?.toInt(),
      slotsCount: (json['slots_count'] as num?)?.toInt(),
      sessionsCount: (json['sessions_count'] as num?)?.toInt(),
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
      gender: json['gender'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      residenceLocation: json['residence_location'] as String?,
      workHours: (json['work_hours'] as num?)?.toInt(),
      onlineExperience: json['online_experience'] as String?,
      internetQuality: json['internet_quality'] as String?,
      techSkills: json['tech_skills'] as String?,
      cvPdfUrl: json['cv_pdf_url'] as String?,
      applicationStatus: json['application_status'] as String?,
      ijazasText: json['ijazas_text'] as String?,
      userData: json['user_data'] == null
          ? null
          : UserData.fromJson(json['user_data'] as Map<String, dynamic>),
      profileData: json['profile_data'] == null
          ? null
          : ProfileData.fromJson(json['profile_data'] as Map<String, dynamic>),
      applicationData: json['application_data'] == null
          ? null
          : ApplicationData.fromJson(
              json['application_data'] as Map<String, dynamic>,
            ),
      reviewsDetails: (json['reviews_details'] as List<dynamic>?)
          ?.map((e) => ReviewDetail.fromJson(e as Map<String, dynamic>))
          .toList(),
      tracks: (json['tracks'] as List<dynamic>?)
          ?.map((e) => Track.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$TeacherModelPublicToJson(TeacherModelPublic instance) =>
    <String, dynamic>{
      'id': instance.id,
      'application_id': instance.applicationId,
      'name': instance.name,
      'photo_url': instance.photoUrl,
      'is_online': instance.isOnline,
      'is_favorite': instance.isFavorite,
      'rating': instance.rating,
      'reviews_count': instance.reviewsCount,
      'students_count': instance.studentsCount,
      'calls_count': instance.callsCount,
      'slots_count': instance.slotsCount,
      'sessions_count': instance.sessionsCount,
      'qualification': instance.qualification,
      'country': instance.country,
      'languages': instance.languages,
      'specialties': instance.specialties,
      'experience_years': instance.experienceYears,
      'about': instance.about,
      'gender': instance.gender,
      'email': instance.email,
      'phone': instance.phone,
      'residence_location': instance.residenceLocation,
      'work_hours': instance.workHours,
      'online_experience': instance.onlineExperience,
      'internet_quality': instance.internetQuality,
      'tech_skills': instance.techSkills,
      'cv_pdf_url': instance.cvPdfUrl,
      'application_status': instance.applicationStatus,
      'ijazas_text': instance.ijazasText,
      'user_data': instance.userData,
      'profile_data': instance.profileData,
      'application_data': instance.applicationData,
      'reviews_details': instance.reviewsDetails,
      'tracks': instance.tracks,
    };

UserData _$UserDataFromJson(Map<String, dynamic> json) => UserData(
  id: (json['id'] as num?)?.toInt(),
  name: json['name'] as String?,
  email: json['email'] as String?,
  emailVerifiedAt: json['email_verified_at'] as String?,
  role: json['role'] as String?,
  createdAt: json['created_at'] as String?,
  updatedAt: json['updated_at'] as String?,
);

Map<String, dynamic> _$UserDataToJson(UserData instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'email': instance.email,
  'email_verified_at': instance.emailVerifiedAt,
  'role': instance.role,
  'created_at': instance.createdAt,
  'updated_at': instance.updatedAt,
};

ProfileData _$ProfileDataFromJson(Map<String, dynamic> json) => ProfileData(
  id: (json['id'] as num?)?.toInt(),
  userId: (json['user_id'] as num?)?.toInt(),
  teacherApplicationId: (json['teacher_application_id'] as num?)?.toInt(),
  minutes: (json['minutes'] as num?)?.toInt(),
  salary: json['salary'] as String?,
  isOnline: (json['is_online'] as num?)?.toInt(),
  createdAt: json['created_at'] as String?,
  updatedAt: json['updated_at'] as String?,
  categoryId: (json['category_id'] as num?)?.toInt(),
  balance: json['balance'] as String?,
  ratingsAvgRating: json['ratings_avg_rating'],
  ratingsCount: (json['ratings_count'] as num?)?.toInt(),
  averageRating: json['average_rating'] as num?,
  profilePhotoPath: json['profile_photo_path'] as String?,
  ratings: (json['ratings'] as List<dynamic>?)
      ?.map((e) => Rating.fromJson(e as Map<String, dynamic>))
      .toList(),
  user: json['user'] == null
      ? null
      : UserData.fromJson(json['user'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ProfileDataToJson(ProfileData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'teacher_application_id': instance.teacherApplicationId,
      'minutes': instance.minutes,
      'salary': instance.salary,
      'is_online': instance.isOnline,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
      'category_id': instance.categoryId,
      'balance': instance.balance,
      'ratings_avg_rating': instance.ratingsAvgRating,
      'ratings_count': instance.ratingsCount,
      'average_rating': instance.averageRating,
      'profile_photo_path': instance.profilePhotoPath,
      'ratings': instance.ratings,
      'user': instance.user,
    };

ApplicationData _$ApplicationDataFromJson(Map<String, dynamic> json) =>
    ApplicationData(
      id: (json['id'] as num?)?.toInt(),
      userId: (json['user_id'] as num?)?.toInt(),
      fullName: json['full_name'] as String?,
      gender: json['gender'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      originCountry: json['origin_country'] as String?,
      residenceLocation: json['residence_location'] as String?,
      qualification: json['qualification'] as String?,
      languages: (json['languages'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      experienceYears: (json['experience_years'] as num?)?.toInt(),
      workHours: (json['work_hours'] as num?)?.toInt(),
      onlineExperience: json['online_experience'] as String?,
      internetQuality: json['internet_quality'] as String?,
      techSkills: json['tech_skills'] as String?,
      ijazasText: json['ijazas_text'] as String?,
      videoPath: json['video_path'] as String?,
      photoPath: json['photo_path'] as String?,
      status: json['status'] as String?,
      tracks: (json['tracks'] as List<dynamic>?)
          ?.map((e) => Track.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$ApplicationDataToJson(ApplicationData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'full_name': instance.fullName,
      'gender': instance.gender,
      'email': instance.email,
      'phone': instance.phone,
      'origin_country': instance.originCountry,
      'residence_location': instance.residenceLocation,
      'qualification': instance.qualification,
      'languages': instance.languages,
      'experience_years': instance.experienceYears,
      'work_hours': instance.workHours,
      'online_experience': instance.onlineExperience,
      'internet_quality': instance.internetQuality,
      'tech_skills': instance.techSkills,
      'ijazas_text': instance.ijazasText,
      'video_path': instance.videoPath,
      'photo_path': instance.photoPath,
      'user_id': instance.userId,
      'status': instance.status,
      'tracks': instance.tracks,
    };

Track _$TrackFromJson(Map<String, dynamic> json) => Track(
  id: (json['id'] as num?)?.toInt(),
  name: json['name'] as String?,
  description: json['description'] as String?,
  targetGroup: json['target_group'] as String?,
  marketingValue: json['marketing_value'] as String?,
  status: json['status'] as String?,
);

Map<String, dynamic> _$TrackToJson(Track instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'target_group': instance.targetGroup,
  'marketing_value': instance.marketingValue,
  'status': instance.status,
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

ReviewDetail _$ReviewDetailFromJson(Map<String, dynamic> json) => ReviewDetail(
  id: (json['id'] as num?)?.toInt(),
  studentName: json['student_name'] as String?,
  rating: json['rating'] as num?,
  comment: json['comment'] as String?,
  date: json['date'] as String?,
);

Map<String, dynamic> _$ReviewDetailToJson(ReviewDetail instance) =>
    <String, dynamic>{
      'id': instance.id,
      'student_name': instance.studentName,
      'rating': instance.rating,
      'comment': instance.comment,
      'date': instance.date,
    };

Rating _$RatingFromJson(Map<String, dynamic> json) => Rating(
  id: (json['id'] as num?)?.toInt(),
  userId: (json['user_id'] as num?)?.toInt(),
  teacherId: (json['teacher_id'] as num?)?.toInt(),
  rating: json['rating'] as num?,
  comment: json['comment'] as String?,
  rateableType: json['rateable_type'] as String?,
  rateableId: (json['rateable_id'] as num?)?.toInt(),
  createdAt: json['created_at'] as String?,
  updatedAt: json['updated_at'] as String?,
  user: json['user'] == null
      ? null
      : UserData.fromJson(json['user'] as Map<String, dynamic>),
);

Map<String, dynamic> _$RatingToJson(Rating instance) => <String, dynamic>{
  'id': instance.id,
  'user_id': instance.userId,
  'teacher_id': instance.teacherId,
  'rating': instance.rating,
  'comment': instance.comment,
  'rateable_type': instance.rateableType,
  'rateable_id': instance.rateableId,
  'created_at': instance.createdAt,
  'updated_at': instance.updatedAt,
  'user': instance.user,
};
