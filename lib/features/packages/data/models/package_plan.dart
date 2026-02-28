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
  final String name;
  final String currency;
  @JsonKey(name: 'rate_to_usd')
  final String rateToUsd;

  UserCountry({
    required this.name,
    required this.currency,
    required this.rateToUsd,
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
  final int id;
  
  @JsonKey(name: 'name')
  final String name;
  
  @JsonKey(name: 'description')
  final String description;

  @JsonKey(name: 'base_minutes')
  final int baseMinutes;
  
  @JsonKey(name: 'bonus_minutes')
  final int bonusMinutes;
  
  @JsonKey(name: 'validity_days')
  final int validityDays;

  @JsonKey(name: 'price_usd')
  final double priceUsd;

  @JsonKey(name: 'local_price')
  final double localPrice;

  @JsonKey(name: 'currency_code')
  final String currencyCode;

  @JsonKey(name: 'currency_symbol')
  final String currencySymbol;

  @JsonKey(name: 'display_price')
  final String displayPrice;
  
  @JsonKey(name: 'is_popular')
  final bool isPopular;

  const PackagePlan({
    required this.id,
    required this.name,
    required this.description,
    required this.baseMinutes,
    required this.bonusMinutes,
    required this.validityDays,
    required this.priceUsd,
    required this.localPrice,
    required this.currencyCode,
    required this.currencySymbol,
    required this.displayPrice,
    this.isPopular = false,
  });

  factory PackagePlan.fromJson(Map<String, dynamic> json) => _$PackagePlanFromJson(json);
  
  Map<String, dynamic> toJson() => _$PackagePlanToJson(this);

  /// Returns a clean, localized price string (e.g., "١٤٠,٠٠٠ فرنك قمري")
  String get localizedPrice {
    // Format number with commas
    final formatter = NumberFormat('#,###');
    final formattedNumber = formatter.format(localPrice);
    
    // Translation logic: Symbol or Code? Let's use Code for translation but Symbol for fallback
    final localizedCurr = currencyCode.localizeCurrency;
    
    // Return formatted string: "140,000 فرنك قمري"
    return '$formattedNumber $localizedCurr';
  }
}
