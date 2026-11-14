import 'package:wrattel/core/networking/api_error_handler.dart';
import 'package:wrattel/core/networking/api_result.dart';
import 'package:wrattel/core/networking/api_services.dart';
import '../models/call_report_response.dart';

class ReportsRepo {
  final ApiServices _apiServices;

  const ReportsRepo(this._apiServices);

  Future<ApiResult<CallReportResponse>> getCallReport(int callId) async {
    try {
      final response = await _apiServices.getCallReport(callId);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<CallReportResponse>> getBookingReport(int bookingId) async {
    try {
      final response = await _apiServices.getBookingReport(bookingId);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }
}

