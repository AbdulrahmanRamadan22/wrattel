import 'package:json_annotation/json_annotation.dart';

part 'favorites_response.g.dart';

@JsonSerializable()
class FavoriteToggleResponse {
  final bool status;
  final String message;
  @JsonKey(name: 'favorite_status')
  final String favoriteStatus;

  FavoriteToggleResponse({
    required this.status,
    required this.message,
    required this.favoriteStatus,
  });

  factory FavoriteToggleResponse.fromJson(Map<String, dynamic> json) =>
      _$FavoriteToggleResponseFromJson(json);
}

@JsonSerializable()
class FavoritesResponse {
  final bool status;
  final String message;
  final FavoritesData data;

  FavoritesResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory FavoritesResponse.fromJson(Map<String, dynamic> json) =>
      _$FavoritesResponseFromJson(json);
}

@JsonSerializable()
class FavoritesData {
  @JsonKey(name: 'current_page')
  final int currentPage;
  final List<FavoriteTeacherModel> data;
  @JsonKey(name: 'last_page')
  final int lastPage;
  @JsonKey(name: 'total')
  final int total;

  FavoritesData({
    required this.currentPage,
    required this.data,
    required this.lastPage,
    required this.total,
  });

  factory FavoritesData.fromJson(Map<String, dynamic> json) =>
      _$FavoritesDataFromJson(json);
}

@JsonSerializable()
class FavoriteTeacherModel {
  final int id;
  final String name;
  @JsonKey(name: 'photo_url')
  final String? photoUrl;
  final String? qualification;
  final String? country;
  @JsonKey(name: 'experience_years')
  final int? experienceYears;
  @JsonKey(name: 'is_online')
  final bool? isOnline;
  final num? rating;
  @JsonKey(name: 'reviews_count')
  final int? reviewsCount;
  @JsonKey(name: 'is_favorite')
  final bool? isFavorite;

  FavoriteTeacherModel({
    required this.id,
    required this.name,
    this.photoUrl,
    this.qualification,
    this.country,
    this.experienceYears,
    this.isOnline,
    this.rating,
    this.reviewsCount,
    this.isFavorite,
  });

  factory FavoriteTeacherModel.fromJson(Map<String, dynamic> json) =>
      _$FavoriteTeacherModelFromJson(json);
}
