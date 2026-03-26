import 'package:json_annotation/json_annotation.dart';

part 'coupon_response.g.dart';

@JsonSerializable()
class CouponResponse {
  final bool? status;
  final String? message;
  final CouponData? data;

  CouponResponse({this.status, this.message, this.data});

  factory CouponResponse.fromJson(Map<String, dynamic> json) =>
      _$CouponResponseFromJson(json);
}

@JsonSerializable()
class CouponData {
  @JsonKey(name: 'package_id')
  final int? packageId;
  @JsonKey(name: 'package_name')
  final String? packageName;
  @JsonKey(name: 'original_price')
  final dynamic originalPrice;
  @JsonKey(name: 'country_currency')
  final String? countryCurrency;
  @JsonKey(name: 'converted_price')
  final dynamic convertedPrice;
  @JsonKey(name: 'discount_percent')
  final int? discountPercent;
  @JsonKey(name: 'discount_amount')
  final dynamic discountAmount;
  @JsonKey(name: 'final_price')
  final dynamic finalPrice;
  @JsonKey(name: 'coupon_used')
  final String? couponUsed;

  CouponData({
    this.packageId,
    this.packageName,
    this.originalPrice,
    this.countryCurrency,
    this.convertedPrice,
    this.discountPercent,
    this.discountAmount,
    this.finalPrice,
    this.couponUsed,
  });

  factory CouponData.fromJson(Map<String, dynamic> json) =>
      _$CouponDataFromJson(json);
}
