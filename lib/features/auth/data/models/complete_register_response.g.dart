// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'complete_register_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CompleteRegisterResponse _$CompleteRegisterResponseFromJson(
  Map<String, dynamic> json,
) => CompleteRegisterResponse(
  status: json['status'] as bool,
  message: json['message'] as String,
  data: CompleteRegisterData.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$CompleteRegisterResponseToJson(
  CompleteRegisterResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'message': instance.message,
  'data': instance.data,
};

CompleteRegisterData _$CompleteRegisterDataFromJson(
  Map<String, dynamic> json,
) => CompleteRegisterData(
  user: RegisteredUser.fromJson(json['user'] as Map<String, dynamic>),
  profile: RegisteredProfile.fromJson(json['profile'] as Map<String, dynamic>),
  token: json['token'] as String,
);

Map<String, dynamic> _$CompleteRegisterDataToJson(
  CompleteRegisterData instance,
) => <String, dynamic>{
  'user': instance.user,
  'profile': instance.profile,
  'token': instance.token,
};

RegisteredUser _$RegisteredUserFromJson(Map<String, dynamic> json) =>
    RegisteredUser(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      email: json['email'] as String,
      emailVerifiedAt: json['email_verified_at'] as String?,
      role: json['role'] as String,
      studentProfile: json['student_profile'] == null
          ? null
          : RegisteredProfile.fromJson(
              json['student_profile'] as Map<String, dynamic>,
            ),
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );

Map<String, dynamic> _$RegisteredUserToJson(RegisteredUser instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'email_verified_at': instance.emailVerifiedAt,
      'role': instance.role,
      'student_profile': instance.studentProfile,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };

RegisteredProfile _$RegisteredProfileFromJson(Map<String, dynamic> json) =>
    RegisteredProfile(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num).toInt(),
      countryId: json['country_id'],
      phone: json['phone'] as String,
      address: json['address'] as String,
      qualification: json['qualification'] as String?,
      professionalStatus: json['professional_status'] as String?,
      gender: json['gender'] as String,
      profilePhotoPath: json['profile_photo_path'] as String?,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );

Map<String, dynamic> _$RegisteredProfileToJson(RegisteredProfile instance) =>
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
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };
