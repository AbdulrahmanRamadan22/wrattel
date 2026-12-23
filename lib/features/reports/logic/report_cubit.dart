import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/networking/api_error_model.dart';
import 'package:wrattel/core/networking/api_result.dart';
import '../data/models/call_report_response.dart';
import '../data/repo/reports_repo.dart';
import '../ui/call_report_screen.dart';
import 'report_state.dart';

class ReportCubit extends Cubit<ReportState> {
  final ReportsRepo _reportsRepo;

  ReportCubit(this._reportsRepo) : super(ReportInitial());

  Future<void> getCallReport(int callId) async {
    emit(ReportLoading());
    final result = await _reportsRepo.getCallReport(callId);
    switch (result) {
      case Success(:final data):
        if (data.data != null) {
          emit(ReportSuccess(data.data!));
        } else {
          emit(ReportFailure(
            const ApiErrorModel(message: 'لا توجد بيانات للتقرير'),
          ));
        }
      case Failure(:final error):
        emit(ReportFailure(error));
    }
  }

  Future<void> getBookingReport(int bookingId) async {
    emit(ReportLoading());
    final result = await _reportsRepo.getBookingReport(bookingId);
    switch (result) {
      case Success(:final data):
        if (data.data != null) {
          emit(ReportSuccess(data.data!));
        } else {
          emit(ReportFailure(
            const ApiErrorModel(message: 'لا توجد بيانات للتقرير'),
          ));
        }
      case Failure(:final error):
        emit(ReportFailure(error));
    }
  }

  /// Tries [preferredType] first and falls back to the other report endpoint
  /// when opened from a notification without a deterministic type.
  Future<void> getReportWithFallback(
    int id, {
    ReportType preferredType = ReportType.booking,
  }) async {
    emit(ReportLoading());
    final firstResult = preferredType == ReportType.call
        ? await _reportsRepo.getCallReport(id)
        : await _reportsRepo.getBookingReport(id);

    if (firstResult is Success<CallReportResponse> &&
        firstResult.data.data != null) {
      emit(ReportSuccess(firstResult.data.data!));
      return;
    }

    final fallbackResult = preferredType == ReportType.call
        ? await _reportsRepo.getBookingReport(id)
        : await _reportsRepo.getCallReport(id);

    switch (fallbackResult) {
      case Success(:final data):
        if (data.data != null) {
          emit(ReportSuccess(data.data!));
        } else {
          emit(ReportFailure(
            const ApiErrorModel(message: 'لا توجد بيانات للتقرير'),
          ));
        }
      case Failure(:final error):
        emit(ReportFailure(error));
    }
  }
}
