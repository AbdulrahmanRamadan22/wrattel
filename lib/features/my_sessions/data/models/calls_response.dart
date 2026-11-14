import 'package:json_annotation/json_annotation.dart';

part 'calls_response.g.dart';

@JsonSerializable()
class CallsResponse {
  final bool? status;
  final CallsData? data;

  CallsResponse({this.status, this.data});

  factory CallsResponse.fromJson(Map<String, dynamic> json) =>
      _$CallsResponseFromJson(json);
}

@JsonSerializable()
class CallsData {
  @JsonKey(name: 'current_page')
  final int? currentPage;
  final List<CallModel>? data;
  @JsonKey(name: 'first_page_url')
  final String? firstPageUrl;
  final int? from;
  @JsonKey(name: 'last_page')
  final int? lastPage;
  @JsonKey(name: 'last_page_url')
  final String? lastPageUrl;
  final List<PaginationLink>? links;
  @JsonKey(name: 'next_page_url')
  final String? nextPageUrl;
  final String? path;
  @JsonKey(name: 'per_page')
  final int? perPage;
  @JsonKey(name: 'prev_page_url')
  final String? prevPageUrl;
  final int? to;
  final int? total;

  CallsData({
    this.currentPage,
    this.data,
    this.firstPageUrl,
    this.from,
    this.lastPage,
    this.lastPageUrl,
    this.links,
    this.nextPageUrl,
    this.path,
    this.perPage,
    this.prevPageUrl,
    this.to,
    this.total,
  });

  factory CallsData.fromJson(Map<String, dynamic> json) =>
      _$CallsDataFromJson(json);
}

@JsonSerializable()
class CallModel {
  final int? id;
  @JsonKey(name: 'teacher_name')
  final String? teacherName;
  @JsonKey(name: 'teacher_id')
  final int? teacherId;
  final String? status;
  @JsonKey(name: 'duration_minutes')
  final int? durationMinutes;
  @JsonKey(name: 'started_at')
  final String? startedAt;
  @JsonKey(name: 'created_at')
  final String? createdAt;
  @JsonKey(name: 'recording_url')
  final String? recordingUrl;
  @JsonKey(name: 'is_rated')
  final bool? isRated;
  @JsonKey(name: 'rating_stars')
  final int? ratingStars;
  @JsonKey(name: 'is_reported')
  final bool? isReported;

  CallModel({
    this.id,
    this.teacherName,
    this.teacherId,
    this.status,
    this.durationMinutes,
    this.startedAt,
    this.createdAt,
    this.recordingUrl,
    this.isRated,
    this.ratingStars,
    this.isReported,
  });

  factory CallModel.fromJson(Map<String, dynamic> json) =>
      _$CallModelFromJson(json);
}

@JsonSerializable()
class PaginationLink {
  final String? url;
  final String? label;
  final int? page;
  final bool? active;

  PaginationLink({this.url, this.label, this.page, this.active});

  factory PaginationLink.fromJson(Map<String, dynamic> json) =>
      _$PaginationLinkFromJson(json);
}
