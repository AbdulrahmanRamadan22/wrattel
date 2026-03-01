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

  AdsData({this.currentPage, this.data});

  factory AdsData.fromJson(Map<String, dynamic> json) =>
      _$AdsDataFromJson(json);
}

@JsonSerializable()
class AdModel {
  final int? id;
  final String? title;
  final String? subtitle;
  @JsonKey(name: 'bg_color')
  final String? bgColor;
  @JsonKey(name: 'image_url')
  final String? imageUrl;
  final CouponModel? coupon;

  AdModel({
    this.id,
    this.title,
    this.subtitle,
    this.bgColor,
    this.imageUrl,
    this.coupon,
  });

  factory AdModel.fromJson(Map<String, dynamic> json) =>
      _$AdModelFromJson(json);
}

@JsonSerializable()
class CouponModel {
  final int? id;
  final String? code;
  final int? percent;

  CouponModel({this.id, this.code, this.percent});

  factory CouponModel.fromJson(Map<String, dynamic> json) =>
      _$CouponModelFromJson(json);
}
