import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/networking/api_error_model.dart';
import 'package:wrattel/core/networking/api_result.dart';
import '../data/repo/reports_repo.dart';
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
}
