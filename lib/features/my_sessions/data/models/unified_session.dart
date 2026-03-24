enum SessionType { private, booked, maqra }

class UnifiedSession {
  final String id;
  final String title;
  final String? teacherName;
  final String? teacherPhoto;
  final String? date;
  final String? time;
  final num? duration;
  final String? recordingUrl;
  final SessionType type;
  final bool isRated;
  final int? rating;
  final String? status;

  UnifiedSession({
    required this.id,
    required this.title,
    this.teacherName,
    this.teacherPhoto,
    this.date,
    this.time,
    this.duration,
    this.recordingUrl,
    required this.type,
    this.isRated = false,
    this.rating,
    this.status,
  });
}
