enum SessionType { private, booked, maqra }

class UnifiedSession {
  final String id;
  final int? rawId;
  final String title;
  final String? teacherName;
  final String? teacherPhoto;
  final String? date;
  final DateTime? parsedDate;
  final String? time;
  final num? duration;
  final String? recordingUrl;
  final SessionType type;
  final bool isRated;
  final int? rating;
  final String? status;
  final bool isReported;

  UnifiedSession({
    required this.id,
    this.rawId,
    required this.title,
    this.teacherName,
    this.teacherPhoto,
    this.date,
    this.parsedDate,
    this.time,
    this.duration,
    this.recordingUrl,
    required this.type,
    this.isRated = false,
    this.rating,
    this.status,
    this.isReported = false,
  });
}
