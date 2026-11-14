// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_packages_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserPackagesResponse _$UserPackagesResponseFromJson(
  Map<String, dynamic> json,
) => UserPackagesResponse(
  status: json['status'] as bool?,
  message: json['message'] as String?,
  country: json['country'] as String?,
  summary: json['summary'] == null
      ? null
      : PackageSummary.fromJson(json['summary'] as Map<String, dynamic>),
  packages: json['packages'] == null
      ? null
      : UserPackagesData.fromJson(json['packages'] as Map<String, dynamic>),
);

Map<String, dynamic> _$UserPackagesResponseToJson(
  UserPackagesResponse instance,
) => <String, dynamic>{
  'status': instance.status,
  'message': instance.message,
  'country': instance.country,
  'summary': instance.summary,
  'packages': instance.packages,
};

PackageSummary _$PackageSummaryFromJson(Map<String, dynamic> json) =>
    PackageSummary(
      totalOriginalMinutes: json['total_original_minutes'] as num?,
      totalRemainingMinutes: json['total_remaining_minutes'] as num?,
      totalActiveRemainingMinutes:
          json['total_active_remaining_minutes'] as num?,
    );

Map<String, dynamic> _$PackageSummaryToJson(PackageSummary instance) =>
    <String, dynamic>{
      'total_original_minutes': instance.totalOriginalMinutes,
      'total_remaining_minutes': instance.totalRemainingMinutes,
      'total_active_remaining_minutes': instance.totalActiveRemainingMinutes,
    };

UserPackagesData _$UserPackagesDataFromJson(Map<String, dynamic> json) =>
    UserPackagesData(
      currentPage: (json['current_page'] as num?)?.toInt(),
      data: (json['data'] as List<dynamic>?)
          ?.whereType<Map<String, dynamic>>()
          .map((e) => UserPackageItem.fromJson(e))
          .toList(),
    );

Map<String, dynamic> _$UserPackagesDataToJson(UserPackagesData instance) =>
    <String, dynamic>{
      'current_page': instance.currentPage,
      'data': instance.data,
    };

UserPackageItem _$UserPackageItemFromJson(Map<String, dynamic> json) =>
    UserPackageItem(
      id: (json['id'] as num?)?.toInt(),
      remainingMinutes: json['remaining_minutes'],
      expiresAt: json['expires_at'] as String?,
      status: json['status'] as String?,
      purchaseDate: json['purchase_date'] as String?,
      purchaseTime: json['purchase_time'] as String?,
      purchaseDatetime: json['purchase_datetime'] as String?,
      package: json['package'] == null
          ? null
          : PackageDetail.fromJson(json['package'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$UserPackageItemToJson(UserPackageItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'remaining_minutes': instance.remainingMinutes,
      'expires_at': instance.expiresAt,
      'status': instance.status,
      'purchase_date': instance.purchaseDate,
      'purchase_time': instance.purchaseTime,
      'purchase_datetime': instance.purchaseDatetime,
      'package': instance.package,
    };

PackageDetail _$PackageDetailFromJson(Map<String, dynamic> json) =>
    PackageDetail(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      baseMinutes: (json['base_minutes'] as num?)?.toInt(),
      bonusMinutes: json['bonus_minutes'],
      validityDays: (json['validity_days'] as num?)?.toInt(),
      description: json['description'] as String?,
      discountPercent: json['discount_percent'] as num?,
      hasDiscount: json['has_discount'] as bool?,
      localOriginalPrice: json['local_original_price'] as num?,
      localFinalPrice: json['local_final_price'] as num?,
      originalPriceUsd: json['original_price_usd'] as num?,
      finalPriceUsd: json['final_price_usd'] as num?,
      currency: json['currency'] as String?,
      currencySymbol: json['currency_symbol'] as String?,
      displayOriginalPrice: json['display_original_price'] as String?,
      displayFinalPrice: json['display_final_price'] as String?,
      priceUsd: json['price_usd'],
      priceLocal: json['price_local'],
    );

Map<String, dynamic> _$PackageDetailToJson(PackageDetail instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'base_minutes': instance.baseMinutes,
      'bonus_minutes': instance.bonusMinutes,
      'validity_days': instance.validityDays,
      'description': instance.description,
      'discount_percent': instance.discountPercent,
      'has_discount': instance.hasDiscount,
      'local_original_price': instance.localOriginalPrice,
      'local_final_price': instance.localFinalPrice,
      'original_price_usd': instance.originalPriceUsd,
      'final_price_usd': instance.finalPriceUsd,
      'currency': instance.currency,
      'currency_symbol': instance.currencySymbol,
      'display_original_price': instance.displayOriginalPrice,
      'display_final_price': instance.displayFinalPrice,
      'price_usd': instance.priceUsd,
      'price_local': instance.priceLocal,
    };
