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
  });

  factory TeacherModelPublic.fromJson(Map<String, dynamic> json) =>
      _$TeacherModelPublicFromJson(json);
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
