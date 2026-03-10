import 'package:json_annotation/json_annotation.dart';

part 'user_packages_response.g.dart';

@JsonSerializable()
class UserPackagesResponse {
  final bool? status;
  final String? message;
  final String? country;
  final PackageSummary? summary;
  final UserPackagesData? packages;

  UserPackagesResponse({
    this.status,
    this.message,
    this.country,
    this.summary,
    this.packages,
  });

  factory UserPackagesResponse.fromJson(Map<String, dynamic> json) =>
      _$UserPackagesResponseFromJson(json);
}

@JsonSerializable()
class PackageSummary {
  @JsonKey(name: 'total_original_minutes')
  final num? totalOriginalMinutes;
  @JsonKey(name: 'total_remaining_minutes')
  final num? totalRemainingMinutes;
  @JsonKey(name: 'total_active_remaining_minutes')
  final num? totalActiveRemainingMinutes;

  PackageSummary({
    this.totalOriginalMinutes,
    this.totalRemainingMinutes,
    this.totalActiveRemainingMinutes,
  });

  factory PackageSummary.fromJson(Map<String, dynamic> json) =>
      _$PackageSummaryFromJson(json);
}

@JsonSerializable()
class UserPackagesData {
  @JsonKey(name: 'current_page')
  final int? currentPage;
  final List<UserPackageItem>? data;

  UserPackagesData({this.currentPage, this.data});

  factory UserPackagesData.fromJson(Map<String, dynamic> json) =>
      _$UserPackagesDataFromJson(json);
}

@JsonSerializable()
class UserPackageItem {
  final int? id;
  @JsonKey(name: 'remaining_minutes')
  final dynamic remainingMinutes;
  @JsonKey(name: 'expires_at')
  final String? expiresAt;
  final String? status;
  final PackageDetail? package;

  UserPackageItem({
    this.id,
    this.remainingMinutes,
    this.expiresAt,
    this.status,
    this.package,
  });

  factory UserPackageItem.fromJson(Map<String, dynamic> json) =>
      _$UserPackageItemFromJson(json);
}

@JsonSerializable()
class PackageDetail {
  final int? id;
  final String? name;
  @JsonKey(name: 'price_usd')
  final String? priceUsd;
  @JsonKey(name: 'price_local')
  final dynamic priceLocal;
  final String? currency;
  @JsonKey(name: 'currency_symbol')
  final String? currencySymbol;
  @JsonKey(name: 'base_minutes')
  final int? baseMinutes;
  @JsonKey(name: 'bonus_minutes')
  final int? bonusMinutes;
  @JsonKey(name: 'validity_days')
  final int? validityDays;
  final String? description;

  PackageDetail({
    this.id,
    this.name,
    this.priceUsd,
    this.priceLocal,
    this.currency,
    this.currencySymbol,
    this.baseMinutes,
    this.bonusMinutes,
    this.validityDays,
    this.description,
  });

  factory PackageDetail.fromJson(Map<String, dynamic> json) =>
      _$PackageDetailFromJson(json);
}
