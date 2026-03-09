// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'buy_package_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BuyPackageRequest _$BuyPackageRequestFromJson(Map<String, dynamic> json) =>
    BuyPackageRequest(
      packageId: (json['package_id'] as num).toInt(),
      couponCode: json['coupon'] as String?,
    );

Map<String, dynamic> _$BuyPackageRequestToJson(BuyPackageRequest instance) =>
    <String, dynamic>{
      'package_id': instance.packageId,
      'coupon': instance.couponCode,
    };
