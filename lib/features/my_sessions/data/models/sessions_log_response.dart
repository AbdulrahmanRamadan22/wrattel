class SessionsLogResponse {
  final bool status;
  final String? message;
  final SessionsLogData? data;

  const SessionsLogResponse({
    this.status = false,
    this.message,
    this.data,
  });

  factory SessionsLogResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return SessionsLogResponse(
      status: json['status'] == true,
      message: json['message']?.toString(),
      data: rawData is Map
          ? SessionsLogData.fromJson(Map<String, dynamic>.from(rawData))
          : null,
    );
  }
}

class SessionsLogData {
  final SessionsLogSummary? summary;
  final List<SessionLogItem> sessions;
  final SessionsLogPagination? pagination;

  const SessionsLogData({
    this.summary,
    this.sessions = const [],
    this.pagination,
  });

  factory SessionsLogData.fromJson(Map<String, dynamic> json) {
    final rawSummary = json['summary'];
    final rawSessions = json['sessions'];
    final rawPagination = json['pagination'];

    return SessionsLogData(
      summary: rawSummary is Map
          ? SessionsLogSummary.fromJson(Map<String, dynamic>.from(rawSummary))
          : null,
      sessions: rawSessions is List
          ? rawSessions
              .whereType<Map>()
              .map((e) => SessionLogItem.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
      pagination: rawPagination is Map
          ? SessionsLogPagination.fromJson(
              Map<String, dynamic>.from(rawPagination),
            )
          : null,
    );
  }
}

class SessionsLogSummary {
  final int totalSessions;
  final double averageRating;

  const SessionsLogSummary({
    this.totalSessions = 0,
    this.averageRating = 0.0,
  });

  factory SessionsLogSummary.fromJson(Map<String, dynamic> json) {
    return SessionsLogSummary(
      totalSessions: _parseInt(json['total_sessions']) ?? 0,
      averageRating: _parseDouble(json['average_rating']) ?? 0.0,
    );
  }
}

class SessionLogItem {
  final int? id;
  final String? type;
  final String? title;
  final String? teacherName;
  final String? teacherPhoto;
  final String? date;
  final num? durationMinutes;
  final String? status;
  final String? recordingUrl;
  final bool isRated;
  final int? ratingStars;
  final bool isReported;

  const SessionLogItem({
    this.id,
    this.type,
    this.title,
    this.teacherName,
    this.teacherPhoto,
    this.date,
    this.durationMinutes,
    this.status,
    this.recordingUrl,
    this.isRated = false,
    this.ratingStars,
    this.isReported = false,
  });

  factory SessionLogItem.fromJson(Map<String, dynamic> json) {
    return SessionLogItem(
      id: _parseInt(json['id']),
      type: json['type']?.toString(),
      title: json['title']?.toString(),
      teacherName: json['teacher_name']?.toString(),
      teacherPhoto: json['teacher_photo']?.toString(),
      date: json['date']?.toString(),
      durationMinutes: _parseNum(json['duration_minutes']),
      status: json['status']?.toString(),
      recordingUrl: json['recording_url']?.toString(),
      isRated: _parseBool(json['is_rated']),
      ratingStars: _parseInt(json['rating_stars']),
      isReported: _parseBool(json['is_reported']),
    );
  }
}

class SessionsLogPagination {
  final int currentPage;
  final int perPage;
  final int total;
  final int totalPages;
  final String? nextPageUrl;

  const SessionsLogPagination({
    this.currentPage = 1,
    this.perPage = 15,
    this.total = 0,
    this.totalPages = 1,
    this.nextPageUrl,
  });

  factory SessionsLogPagination.fromJson(Map<String, dynamic> json) {
    return SessionsLogPagination(
      currentPage: _parseInt(json['current_page']) ?? 1,
      perPage: _parseInt(json['per_page']) ?? 15,
      total: _parseInt(json['total']) ?? 0,
      totalPages: _parseInt(json['total_pages']) ?? 1,
      nextPageUrl: json['next_page_url']?.toString(),
    );
  }
}

int? _parseInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v.trim()) ?? double.tryParse(v.trim())?.toInt();
  return null;
}

double? _parseDouble(dynamic v) {
  if (v is double) return v;
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v.trim());
  return null;
}

num? _parseNum(dynamic v) {
  if (v is num) return v;
  if (v is String) return num.tryParse(v.trim());
  return null;
}

bool _parseBool(dynamic v) {
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) {
    final s = v.trim().toLowerCase();
    return s == 'true' || s == '1';
  }
  return false;
}
