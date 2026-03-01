import 'package:json_annotation/json_annotation.dart';

part 'tracks_response.g.dart';

@JsonSerializable()
class TracksResponse {
  final bool? status;
  final String? message;
  final TracksData? data;

  TracksResponse({this.status, this.message, this.data});

  factory TracksResponse.fromJson(Map<String, dynamic> json) =>
      _$TracksResponseFromJson(json);
}

@JsonSerializable()
class TracksData {
  @JsonKey(name: 'current_page')
  final int? currentPage;
  final List<TrackModel>? data;

  TracksData({this.currentPage, this.data});

  factory TracksData.fromJson(Map<String, dynamic> json) =>
      _$TracksDataFromJson(json);
}

@JsonSerializable()
class TrackModel {
  final int? id;
  final String? name;
  @JsonKey(name: 'target_group')
  final String? targetGroup;
  @JsonKey(name: 'marketing_value')
  final String? marketingValue;
  final String? description;
  @JsonKey(name: 'icon_url')
  final String? iconUrl;
  @JsonKey(name: 'created_at')
  final String? createdAt;

  TrackModel({
    this.id,
    this.name,
    this.targetGroup,
    this.marketingValue,
    this.description,
    this.iconUrl,
    this.createdAt,
  });

  factory TrackModel.fromJson(Map<String, dynamic> json) =>
      _$TrackModelFromJson(json);
}
