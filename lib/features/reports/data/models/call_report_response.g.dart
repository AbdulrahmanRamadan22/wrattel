// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'call_report_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CallReportResponse _$CallReportResponseFromJson(Map<String, dynamic> json) =>
    CallReportResponse(
      status: json['status'] as bool?,
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : CallReportData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CallReportResponseToJson(CallReportResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'message': instance.message,
      'data': instance.data,
    };

CallReportData _$CallReportDataFromJson(Map<String, dynamic> json) =>
    CallReportData(
      id: (json['id'] as num?)?.toInt(),
      teacherName: json['teacher_name'] as String?,
      teacherId: (json['teacher_id'] as num?)?.toInt(),
      teacherPhoto: json['teacher_photo'] as String?,
      attendanceStatus: json['attendance_status'] as String?,
      receptionLevel: json['reception_level'] as String?,
      notes: json['notes'] as String?,
      sessionContent: json['session_content'] as String?,
      report: json['report'] as String?,
      reportableType: json['reportable_type'] as String?,
      reportableId: (json['reportable_id'] as num?)?.toInt(),
      callId: (json['call_id'] as num?)?.toInt(),
      studentId: (json['student_id'] as num?)?.toInt(),
      studentName: json['student_name'] as String?,
      studentPhoto: json['student_photo'] as String?,
      recitationText: json['recitation_text'] as String?,
      recitationGrade: json['recitation_grade'],
      tajweedGrade: json['tajweed_grade'],
      memorizationGrade: json['memorization_grade'],
      understandingGrade: json['understanding_grade'],
      behaviorGrade: json['behavior_grade'],
      overallGrade: json['overall_grade'],
      attendanceGrade: json['attendance_grade'],
      teacherNotes: json['teacher_notes'] as String?,
      nextLessonPlan: json['next_lesson_plan'] as String?,
      completedSurahs: (json['completed_surahs'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      completedPages: json['completed_pages'],
      sessionDate: json['session_date'] as String?,
      sessionDuration: json['session_duration'],
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
    );

Map<String, dynamic> _$CallReportDataToJson(CallReportData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'teacher_name': instance.teacherName,
      'teacher_id': instance.teacherId,
      'teacher_photo': instance.teacherPhoto,
      'attendance_status': instance.attendanceStatus,
      'reception_level': instance.receptionLevel,
      'notes': instance.notes,
      'session_content': instance.sessionContent,
      'report': instance.report,
      'reportable_type': instance.reportableType,
      'reportable_id': instance.reportableId,
      'call_id': instance.callId,
      'student_id': instance.studentId,
      'student_name': instance.studentName,
      'student_photo': instance.studentPhoto,
      'recitation_text': instance.recitationText,
      'recitation_grade': instance.recitationGrade,
      'tajweed_grade': instance.tajweedGrade,
      'memorization_grade': instance.memorizationGrade,
      'understanding_grade': instance.understandingGrade,
      'behavior_grade': instance.behaviorGrade,
      'overall_grade': instance.overallGrade,
      'attendance_grade': instance.attendanceGrade,
      'teacher_notes': instance.teacherNotes,
      'next_lesson_plan': instance.nextLessonPlan,
      'completed_surahs': instance.completedSurahs,
      'completed_pages': instance.completedPages,
      'session_date': instance.sessionDate,
      'session_duration': instance.sessionDuration,
      'created_at': instance.createdAt,
      'updated_at': instance.updatedAt,
    };
