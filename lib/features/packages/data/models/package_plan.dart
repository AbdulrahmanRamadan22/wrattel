import 'package:intl/intl.dart' hide TextDirection;
import 'package:json_annotation/json_annotation.dart';
import 'package:wrattel/core/helpers/extensions.dart';

part 'package_plan.g.dart';

@JsonSerializable()
class PackagesResponse {
  final bool status;
  final String message;
  @JsonKey(name: 'user_country')
  final UserCountry userCountry;
  final PackagesData packages;

  PackagesResponse({
    required this.status,
    required this.message,
    required this.userCountry,
    required this.packages,
  });

  factory PackagesResponse.fromJson(Map<String, dynamic> json) => _$PackagesResponseFromJson(json);
}

@JsonSerializable()
class UserCountry {
  final String? name;
  final String? currency;
  @JsonKey(name: 'rate_to_usd')
  final dynamic rateToUsd;

  UserCountry({
    this.name,
    this.currency,
    this.rateToUsd,
  });

  factory UserCountry.fromJson(Map<String, dynamic> json) => _$UserCountryFromJson(json);
}

@JsonSerializable()
class PackagesData {
  @JsonKey(name: 'current_page')
  final int currentPage;
  final List<PackagePlan> data;
  final int total;

  PackagesData({
    required this.currentPage,
    required this.data,
    required this.total,
  });

  factory PackagesData.fromJson(Map<String, dynamic> json) => _$PackagesDataFromJson(json);
}

@JsonSerializable()
class PackagePlan {
  @JsonKey(name: 'id')
  final int? id;
  
  @JsonKey(name: 'name')
  final String? name;
  
  @JsonKey(name: 'description')
  final String? description;

  @JsonKey(name: 'base_minutes')
  final int? baseMinutes;
  
  @JsonKey(name: 'bonus_minutes')
  final int? bonusMinutes;
  
  @JsonKey(name: 'validity_days')
  final int? validityDays;

  @JsonKey(name: 'is_best_seller')
  final bool? isBestSeller;

  @JsonKey(name: 'discount_percent')
  final int? discountPercent;

  @JsonKey(name: 'has_discount')
  final bool? hasDiscount;

  @JsonKey(name: 'local_original_price')
  final dynamic localOriginalPrice;

  @JsonKey(name: 'local_final_price')
  final dynamic localFinalPrice;

  @JsonKey(name: 'original_price_usd')
  final dynamic originalPriceUsd;

  @JsonKey(name: 'final_price_usd')
  final dynamic finalPriceUsd;

  @JsonKey(name: 'currency_code')
  final String? currencyCode;

  @JsonKey(name: 'currency_symbol')
  final String? currencySymbol;

  @JsonKey(name: 'display_original_price')
  final String? displayOriginalPrice;

  @JsonKey(name: 'display_final_price')
  final String? displayFinalPrice;

  const PackagePlan({
    this.id,
    this.name,
    this.description,
    this.baseMinutes,
    this.bonusMinutes,
    this.validityDays,
    this.isBestSeller,
    this.discountPercent,
    this.hasDiscount,
    this.localOriginalPrice,
    this.localFinalPrice,
    this.originalPriceUsd,
    this.finalPriceUsd,
    this.currencyCode,
    this.currencySymbol,
    this.displayOriginalPrice,
    this.displayFinalPrice,
  });

  factory PackagePlan.fromJson(Map<String, dynamic> json) => _$PackagePlanFromJson(json);
  
  Map<String, dynamic> toJson() => _$PackagePlanToJson(this);

  /// Returns a clean, localized price string 
  String get localizedPrice {
    if (localFinalPrice == null) return '';
    // Format number with commas
    final formatter = NumberFormat('#,###');
    final formattedNumber = formatter.format(localFinalPrice);
    
    // Translation logic: Symbol or Code? Let's use Code for translation but Symbol for fallback
    final localizedCurr = currencyCode?.localizeCurrency ?? currencySymbol ?? '';
    
    return '$formattedNumber $localizedCurr';
  }

  String get localizedOriginalPrice {
    if (localOriginalPrice == null) return '';
    // Format number with commas
    final formatter = NumberFormat('#,###');
    final formattedNumber = formatter.format(localOriginalPrice);
    
    // Translation logic: Symbol or Code? Let's use Code for translation but Symbol for fallback
    final localizedCurr = currencyCode?.localizeCurrency ?? currencySymbol ?? '';
    
    return '$formattedNumber $localizedCurr';
  }
}

