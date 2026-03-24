import 'package:json_annotation/json_annotation.dart';

part 'ads_response.g.dart';

@JsonSerializable()
class AdsResponse {
  final bool? status;
  final String? message;
  final AdsData? data;

  AdsResponse({this.status, this.message, this.data});

  factory AdsResponse.fromJson(Map<String, dynamic> json) =>
      _$AdsResponseFromJson(json);
}

@JsonSerializable()
class AdsData {
  @JsonKey(name: 'current_page')
  final int? currentPage;
  final List<AdModel>? data;
  @JsonKey(name: 'first_page_url')
  final String? firstPageUrl;
  final int? from;
  @JsonKey(name: 'last_page')
  final int? lastPage;
  @JsonKey(name: 'last_page_url')
  final String? lastPageUrl;
  @JsonKey(name: 'next_page_url')
  final String? nextPageUrl;
  final String? path;
  @JsonKey(name: 'per_page')
  final int? perPage;
  @JsonKey(name: 'prev_page_url')
  final String? prevPageUrl;
  final int? to;
  final int? total;

  AdsData({
    this.currentPage,
    this.data,
    this.firstPageUrl,
    this.from,
    this.lastPage,
    this.lastPageUrl,
    this.nextPageUrl,
    this.path,
    this.perPage,
    this.prevPageUrl,
    this.to,
    this.total,
  });

  factory AdsData.fromJson(Map<String, dynamic> json) =>
      _$AdsDataFromJson(json);
}

@JsonSerializable()
class AdModel {
  final int? id;
  @JsonKey(name: 'image_url')
  final String? imageUrl;
  final String? link;

  AdModel({
    this.id,
    this.imageUrl,
    this.link,
  });

  factory AdModel.fromJson(Map<String, dynamic> json) =>
      _$AdModelFromJson(json);
}
