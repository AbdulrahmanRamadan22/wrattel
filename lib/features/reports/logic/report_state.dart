import 'package:wrattel/core/networking/api_error_model.dart';
import '../data/models/call_report_response.dart';

abstract class ReportState {}

class ReportInitial extends ReportState {}

class ReportLoading extends ReportState {}

class ReportSuccess extends ReportState {
  final CallReportData report;
  ReportSuccess(this.report);
}

class ReportFailure extends ReportState {
  final ApiErrorModel error;
  ReportFailure(this.error);
}

