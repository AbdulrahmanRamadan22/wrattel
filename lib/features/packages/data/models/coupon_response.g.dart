// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'coupon_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CouponResponse _$CouponResponseFromJson(Map<String, dynamic> json) =>
    CouponResponse(
      status: json['status'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : CouponData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CouponResponseToJson(CouponResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'data': instance.data,
    };

CouponData _$CouponDataFromJson(Map<String, dynamic> json) => CouponData(
  packageId: (json['package_id'] as num?)?.toInt(),
  packageName: json['package_name'] as String?,
  originalPrice: json['original_price'],
  countryCurrency: json['country_currency'] as String?,
  convertedPrice: json['converted_price'],
  discountPercent: (json['discount_percent'] as num?)?.toInt(),
  discountAmount: json['discount_amount'],
  finalPrice: json['final_price'],
  couponUsed: json['coupon_used'] as String?,
);

Map<String, dynamic> _$CouponDataToJson(CouponData instance) =>
    <String, dynamic>{
      'package_id': instance.packageId,
      'package_name': instance.packageName,
      'original_price': instance.originalPrice,
      'country_currency': instance.countryCurrency,
      'converted_price': instance.convertedPrice,
      'discount_percent': instance.discountPercent,
      'discount_amount': instance.discountAmount,
      'final_price': instance.finalPrice,
      'coupon_used': instance.couponUsed,
    };
