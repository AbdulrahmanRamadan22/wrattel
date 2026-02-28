// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'package_plan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PackagesResponse _$PackagesResponseFromJson(Map<String, dynamic> json) =>
    PackagesResponse(
      status: json['status'] as bool,
      message: json['message'] as String,
      userCountry: UserCountry.fromJson(
        json['user_country'] as Map<String, dynamic>,
      ),
      packages: PackagesData.fromJson(json['packages'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$PackagesResponseToJson(PackagesResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'user_country': instance.userCountry,
      'packages': instance.packages,
    };

UserCountry _$UserCountryFromJson(Map<String, dynamic> json) => UserCountry(
  name: json['name'] as String,
  currency: json['currency'] as String,
  rateToUsd: json['rate_to_usd'] as String,
);

Map<String, dynamic> _$UserCountryToJson(UserCountry instance) =>
    <String, dynamic>{
      'name': instance.name,
      'currency': instance.currency,
      'rate_to_usd': instance.rateToUsd,
    };

PackagesData _$PackagesDataFromJson(Map<String, dynamic> json) => PackagesData(
  currentPage: (json['current_page'] as num).toInt(),
  data: (json['data'] as List<dynamic>)
      .map((e) => PackagePlan.fromJson(e as Map<String, dynamic>))
      .toList(),
  total: (json['total'] as num).toInt(),
);

Map<String, dynamic> _$PackagesDataToJson(PackagesData instance) =>
    <String, dynamic>{
      'current_page': instance.currentPage,
      'data': instance.data,
      'total': instance.total,
    };

PackagePlan _$PackagePlanFromJson(Map<String, dynamic> json) => PackagePlan(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  description: json['description'] as String,
  baseMinutes: (json['base_minutes'] as num).toInt(),
  bonusMinutes: (json['bonus_minutes'] as num).toInt(),
  validityDays: (json['validity_days'] as num).toInt(),
  priceUsd: (json['price_usd'] as num).toDouble(),
  localPrice: (json['local_price'] as num).toDouble(),
  currencyCode: json['currency_code'] as String,
  currencySymbol: json['currency_symbol'] as String,
  displayPrice: json['display_price'] as String,
  isPopular: json['is_popular'] as bool? ?? false,
);

Map<String, dynamic> _$PackagePlanToJson(PackagePlan instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'base_minutes': instance.baseMinutes,
      'bonus_minutes': instance.bonusMinutes,
      'validity_days': instance.validityDays,
      'price_usd': instance.priceUsd,
      'local_price': instance.localPrice,
      'currency_code': instance.currencyCode,
      'currency_symbol': instance.currencySymbol,
      'display_price': instance.displayPrice,
      'is_popular': instance.isPopular,
    };
