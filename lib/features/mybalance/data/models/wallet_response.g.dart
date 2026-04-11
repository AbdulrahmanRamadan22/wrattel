// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WalletResponse _$WalletResponseFromJson(Map<String, dynamic> json) =>
    WalletResponse(
      status: json['status'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : WalletData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$WalletResponseToJson(WalletResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'data': instance.data,
    };

WalletData _$WalletDataFromJson(Map<String, dynamic> json) => WalletData(
  summary: json['summary'] == null
      ? null
      : WalletSummary.fromJson(json['summary'] as Map<String, dynamic>),
  learningStats: json['learning_stats'] == null
      ? null
      : LearningStats.fromJson(json['learning_stats'] as Map<String, dynamic>),
  packagesDetails: (json['packages_details'] as List<dynamic>?)
      ?.map((e) => PackageDetail.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$WalletDataToJson(WalletData instance) =>
    <String, dynamic>{
      'summary': instance.summary,
      'learning_stats': instance.learningStats,
      'packages_details': instance.packagesDetails,
    };

WalletSummary _$WalletSummaryFromJson(Map<String, dynamic> json) =>
    WalletSummary(
      availableMinutes: _$toInt(json['available_minutes']),
      totalOriginalMinutes: _$toInt(json['total_original_minutes']),
      balanceText: json['balance_text'] as String?,
      usedMinutes: _$toInt(json['used_minutes']),
      expiredMinutes: _$toInt(json['expired_minutes']),
    );

Map<String, dynamic> _$WalletSummaryToJson(WalletSummary instance) =>
    <String, dynamic>{
      'available_minutes': instance.availableMinutes,
      'total_original_minutes': instance.totalOriginalMinutes,
      'balance_text': instance.balanceText,
      'used_minutes': instance.usedMinutes,
      'expired_minutes': instance.expiredMinutes,
    };

LearningStats _$LearningStatsFromJson(Map<String, dynamic> json) =>
    LearningStats(
      totalHours: _$toInt(json['total_hours']),
      totalMinutes: _$toInt(json['total_minutes']),
      formatted: json['formatted'] as String?,
    );

Map<String, dynamic> _$LearningStatsToJson(LearningStats instance) =>
    <String, dynamic>{
      'total_hours': instance.totalHours,
      'total_minutes': instance.totalMinutes,
      'formatted': instance.formatted,
    };

PackageDetail _$PackageDetailFromJson(Map<String, dynamic> json) =>
    PackageDetail(
      packageName: json['package_name'] as String?,
      remaining: json['remaining'] as String?,
      totalOriginal: _$toInt(json['total_original']),
      textFormat: json['text_format'] as String?,
      isExpired: json['is_expired'] as bool?,
      expiryDate: json['expiry_date'] as String?,
      status: json['status'] as String?,
    );

Map<String, dynamic> _$PackageDetailToJson(PackageDetail instance) =>
    <String, dynamic>{
      'package_name': instance.packageName,
      'remaining': instance.remaining,
      'total_original': instance.totalOriginal,
      'text_format': instance.textFormat,
      'is_expired': instance.isExpired,
      'expiry_date': instance.expiryDate,
      'status': instance.status,
    };
