class AppVersionResponse {
  final bool status;
  final String? message;
  final AppVersionData? data;

  const AppVersionResponse({
    required this.status,
    this.message,
    this.data,
  });

  factory AppVersionResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return AppVersionResponse(
      status: json['status'] == true,
      message: json['message']?.toString(),
      data: rawData is Map
          ? AppVersionData.fromJson(Map<String, dynamic>.from(rawData))
          : null,
    );
  }
}

class AppVersionData {
  final String? appType;
  final String? platform;
  final String? minVersion;
  final int? minBuildNumber;
  final String? latestVersion;
  final int? latestBuildNumber;
  final bool forceUpdate;
  final bool updateAvailable;
  final String? storeUrl;
  final String? titleAr;
  final String? titleEn;
  final String? messageAr;
  final String? messageEn;

  const AppVersionData({
    this.appType,
    this.platform,
    this.minVersion,
    this.minBuildNumber,
    this.latestVersion,
    this.latestBuildNumber,
    this.forceUpdate = false,
    this.updateAvailable = false,
    this.storeUrl,
    this.titleAr,
    this.titleEn,
    this.messageAr,
    this.messageEn,
  });

  factory AppVersionData.fromJson(Map<String, dynamic> json) {
    int? toInt(dynamic v) => v is int ? v : int.tryParse(v?.toString() ?? '');
    bool toBool(dynamic v) {
      if (v is bool) return v;
      if (v is num) return v != 0;
      if (v is String) {
        final s = v.toLowerCase();
        return s == 'true' || s == '1';
      }
      return false;
    }

    return AppVersionData(
      appType: json['app_type']?.toString(),
      platform: json['platform']?.toString(),
      minVersion: json['min_version']?.toString(),
      minBuildNumber: toInt(json['min_build_number']),
      latestVersion: json['latest_version']?.toString(),
      latestBuildNumber: toInt(json['latest_build_number']),
      forceUpdate: toBool(json['force_update']),
      updateAvailable: toBool(json['update_available']),
      storeUrl: json['store_url']?.toString(),
      titleAr: json['title_ar']?.toString(),
      titleEn: json['title_en']?.toString(),
      messageAr: json['message_ar']?.toString(),
      messageEn: json['message_en']?.toString(),
    );
  }

  String localizedTitle({required bool isArabic}) {
    if (isArabic) {
      if (titleAr != null && titleAr!.trim().isNotEmpty) return titleAr!.trim();
      if (titleEn != null && titleEn!.trim().isNotEmpty) return titleEn!.trim();
      return 'يتوفر تحديث جديد';
    }
    if (titleEn != null && titleEn!.trim().isNotEmpty) return titleEn!.trim();
    if (titleAr != null && titleAr!.trim().isNotEmpty) return titleAr!.trim();
    return 'New Update Available';
  }

  String localizedMessage({required bool isArabic, String? fallback}) {
    if (isArabic) {
      if (messageAr != null && messageAr!.trim().isNotEmpty) {
        return messageAr!.trim();
      }
      if (fallback != null && fallback.trim().isNotEmpty) {
        return fallback.trim();
      }
      if (messageEn != null && messageEn!.trim().isNotEmpty) {
        return messageEn!.trim();
      }
      return 'يتوفر إصدار جديد يتضمن تحسينات مهمة. يرجى التحديث للمتابعة.';
    }
    if (messageEn != null && messageEn!.trim().isNotEmpty) {
      return messageEn!.trim();
    }
    if (fallback != null && fallback.trim().isNotEmpty) {
      return fallback.trim();
    }
    if (messageAr != null && messageAr!.trim().isNotEmpty) {
      return messageAr!.trim();
    }
    return 'A new version with important improvements is available. Please update to continue.';
  }
}
