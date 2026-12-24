// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorites_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FavoriteToggleResponse _$FavoriteToggleResponseFromJson(
  Map<String, dynamic> json,
) => FavoriteToggleResponse(
  status: json['status'] as bool,
  message: json['message'] as String,
  favoriteStatus: json['favorite_status'] as String,
);

Map<String, dynamic> _$FavoriteToggleResponseToJson(
  FavoriteToggleResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'message': instance.message,
  'favorite_status': instance.favoriteStatus,
};

FavoritesResponse _$FavoritesResponseFromJson(Map<String, dynamic> json) =>
    FavoritesResponse(
      status: json['status'] as bool,
      message: json['message'] as String,
      data: FavoritesData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$FavoritesResponseToJson(FavoritesResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'data': instance.data,
    };

FavoritesData _$FavoritesDataFromJson(Map<String, dynamic> json) =>
    FavoritesData(
      currentPage: (json['current_page'] as num).toInt(),
      data: (json['data'] as List<dynamic>)
          .map((e) => FavoriteTeacherModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      lastPage: (json['last_page'] as num).toInt(),
      total: (json['total'] as num).toInt(),
    );

Map<String, dynamic> _$FavoritesDataToJson(FavoritesData instance) =>
    <String, dynamic>{
      'current_page': instance.currentPage,
      'data': instance.data,
      'last_page': instance.lastPage,
      'total': instance.total,
    };

FavoriteTeacherModel _$FavoriteTeacherModelFromJson(
  Map<String, dynamic> json,
) => FavoriteTeacherModel(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  photoUrl: json['photo_url'] as String?,
  qualification: json['qualification'] as String?,
  country: json['country'] as String?,
  experienceYears: (json['experience_years'] as num?)?.toInt(),
  isOnline: json['is_online'] as bool?,
  rating: json['rating'] as num?,
  reviewsCount: (json['reviews_count'] as num?)?.toInt(),
  isFavorite: json['is_favorite'] as bool?,
);

Map<String, dynamic> _$FavoriteTeacherModelToJson(
  FavoriteTeacherModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'photo_url': instance.photoUrl,
  'qualification': instance.qualification,
  'country': instance.country,
  'experience_years': instance.experienceYears,
  'is_online': instance.isOnline,
  'rating': instance.rating,
  'reviews_count': instance.reviewsCount,
  'is_favorite': instance.isFavorite,
};
