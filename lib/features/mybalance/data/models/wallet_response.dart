import 'package:json_annotation/json_annotation.dart';

part 'wallet_response.g.dart';

int? _$toInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) {
    return double.tryParse(value)?.toInt();
  }
  return null;
}

@JsonSerializable()
class WalletResponse {
  final bool? status;
  final String? message;
  final WalletData? data;

  WalletResponse({this.status, this.message, this.data});

  factory WalletResponse.fromJson(Map<String, dynamic> json) =>
      _$WalletResponseFromJson(json);
}

@JsonSerializable()
class WalletData {
  final WalletSummary? summary;
  @JsonKey(name: 'learning_stats')
  final LearningStats? learningStats;
  @JsonKey(name: 'packages_details')
  final List<PackageDetail>? packagesDetails;

  WalletData({this.summary, this.learningStats, this.packagesDetails});

  factory WalletData.fromJson(Map<String, dynamic> json) =>
      _$WalletDataFromJson(json);
}

@JsonSerializable()
class WalletSummary {
  @JsonKey(name: 'available_minutes', fromJson: _$toInt)
  final int? availableMinutes;
  @JsonKey(name: 'total_original_minutes', fromJson: _$toInt)
  final int? totalOriginalMinutes;
  @JsonKey(name: 'balance_text')
  final String? balanceText;
  @JsonKey(name: 'used_minutes', fromJson: _$toInt)
  final int? usedMinutes;
  @JsonKey(name: 'expired_minutes', fromJson: _$toInt)
  final int? expiredMinutes;

  WalletSummary({
    this.availableMinutes,
    this.totalOriginalMinutes,
    this.balanceText,
    this.usedMinutes,
    this.expiredMinutes,
  });

  factory WalletSummary.fromJson(Map<String, dynamic> json) =>
      _$WalletSummaryFromJson(json);
}

@JsonSerializable()
class LearningStats {
  @JsonKey(name: 'total_hours', fromJson: _$toInt)
  final int? totalHours;
  @JsonKey(name: 'total_minutes', fromJson: _$toInt)
  final int? totalMinutes;
  final String? formatted;

  LearningStats({this.totalHours, this.totalMinutes, this.formatted});

  factory LearningStats.fromJson(Map<String, dynamic> json) =>
      _$LearningStatsFromJson(json);
}

@JsonSerializable()
class PackageDetail {
  @JsonKey(name: 'package_name')
  final String? packageName;
  @JsonKey(fromJson: _$toInt)
  final int? remaining;
  @JsonKey(name: 'total_original', fromJson: _$toInt)
  final int? totalOriginal;
  @JsonKey(name: 'text_format')
  final String? textFormat;
  @JsonKey(name: 'is_expired')
  final bool? isExpired;
  @JsonKey(name: 'expiry_date')
  final String? expiryDate;
  final String? status;

  PackageDetail({
    this.packageName,
    this.remaining,
    this.totalOriginal,
    this.textFormat,
    this.isExpired,
    this.expiryDate,
    this.status,
  });

  factory PackageDetail.fromJson(Map<String, dynamic> json) =>
      _$PackageDetailFromJson(json);
}
