import 'package:json_annotation/json_annotation.dart';

part 'call_report_response.g.dart';

@JsonSerializable()
class CallReportResponse {
  final bool? status;
  final String? message;
  final CallReportData? data;

  CallReportResponse({this.status, this.message, this.data});

  factory CallReportResponse.fromJson(Map<String, dynamic> json) =>
      _$CallReportResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CallReportResponseToJson(this);
}

@JsonSerializable()
class CallReportData {
  final int? id;

  @JsonKey(name: 'teacher_name')
  final String? teacherName;

  @JsonKey(name: 'teacher_id')
  final int? teacherId;

  @JsonKey(name: 'teacher_photo')
  final String? teacherPhoto;

  @JsonKey(name: 'attendance_status')
  final String? attendanceStatus;

  @JsonKey(name: 'reception_level')
  final String? receptionLevel;

  final String? notes;

  @JsonKey(name: 'session_content')
  final String? sessionContent;

  final String? report;

  @JsonKey(name: 'reportable_type')
  final String? reportableType;

  @JsonKey(name: 'reportable_id')
  final int? reportableId;

  @JsonKey(name: 'call_id')
  final int? callId;

  @JsonKey(name: 'student_id')
  final int? studentId;

  @JsonKey(name: 'student_name')
  final String? studentName;

  @JsonKey(name: 'student_photo')
  final String? studentPhoto;

  @JsonKey(name: 'recitation_text')
  final String? recitationText;

  @JsonKey(name: 'recitation_grade')
  final dynamic recitationGrade;

  @JsonKey(name: 'tajweed_grade')
  final dynamic tajweedGrade;

  @JsonKey(name: 'memorization_grade')
  final dynamic memorizationGrade;

  @JsonKey(name: 'understanding_grade')
  final dynamic understandingGrade;

  @JsonKey(name: 'behavior_grade')
  final dynamic behaviorGrade;

  @JsonKey(name: 'overall_grade')
  final dynamic overallGrade;

  @JsonKey(name: 'attendance_grade')
  final dynamic attendanceGrade;

  @JsonKey(name: 'teacher_notes')
  final String? teacherNotes;

  @JsonKey(name: 'next_lesson_plan')
  final String? nextLessonPlan;

  @JsonKey(name: 'completed_surahs')
  final List<String>? completedSurahs;

  @JsonKey(name: 'completed_pages')
  final dynamic completedPages;

  @JsonKey(name: 'session_date')
  final String? sessionDate;

  @JsonKey(name: 'session_duration')
  final dynamic sessionDuration;

  @JsonKey(name: 'created_at')
  final String? createdAt;

  @JsonKey(name: 'updated_at')
  final String? updatedAt;

  CallReportData({
    this.id,
    this.teacherName,
    this.teacherId,
    this.teacherPhoto,
    this.attendanceStatus,
    this.receptionLevel,
    this.notes,
    this.sessionContent,
    this.report,
    this.reportableType,
    this.reportableId,
    this.callId,
    this.studentId,
    this.studentName,
    this.studentPhoto,
    this.recitationText,
    this.recitationGrade,
    this.tajweedGrade,
    this.memorizationGrade,
    this.understandingGrade,
    this.behaviorGrade,
    this.overallGrade,
    this.attendanceGrade,
    this.teacherNotes,
    this.nextLessonPlan,
    this.completedSurahs,
    this.completedPages,
    this.sessionDate,
    this.sessionDuration,
    this.createdAt,
    this.updatedAt,
  });

  factory CallReportData.fromJson(Map<String, dynamic> json) =>
      _$CallReportDataFromJson(json);

  Map<String, dynamic> toJson() => _$CallReportDataToJson(this);

  /// Parse a grade value safely from dynamic (int, double, String, or null)
  static double? parseGrade(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  double? get recitationGradeDouble => parseGrade(recitationGrade);
  double? get tajweedGradeDouble => parseGrade(tajweedGrade);
  double? get memorizationGradeDouble => parseGrade(memorizationGrade);
  double? get understandingGradeDouble => parseGrade(understandingGrade);
  double? get behaviorGradeDouble => parseGrade(behaviorGrade);
  double? get overallGradeDouble => parseGrade(overallGrade);
  double? get attendanceGradeDouble => parseGrade(attendanceGrade);

  /// Convenient getters that coalesce between the new backend format and potential extended fields
  String? get effectiveNotes => notes ?? teacherNotes ?? report;
  String? get effectiveSessionContent => sessionContent ?? recitationText;
}

