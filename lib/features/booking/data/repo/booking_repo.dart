import 'package:wrattel/core/networking/api_error_handler.dart';
import 'package:wrattel/core/networking/api_result.dart';
import 'package:wrattel/core/networking/api_services.dart';
import '../models/booking_response.dart';
import '../models/teacher_availability_response.dart';
import '../models/book_slot_response.dart';
import '../models/join_call_response.dart';

class BookingRepo {
  final ApiServices _apiServices;

  BookingRepo(this._apiServices);

  Future<ApiResult<BookingUpcomingResponse>> getUpcomingBookings({
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final response = await _apiServices.getUpcomingBookings(page, perPage);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<BookingHistoryResponse>> getBookingHistory({
    int page = 1,
    int perPage = 15,
  }) async {
    try {
      final response = await _apiServices.getBookingHistory(page, perPage);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<TeacherAvailabilityResponse>> getTeacherAvailableSlots({
    required int teacherId,
    int page = 1,
    int perPage = 100, // Fetch many to cover calendar
  }) async {
    try {
      final response =
          await _apiServices.getTeacherAvailableSlots(teacherId, page, perPage);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<BookSlotResponse>> bookSlot(int slotId) async {
    try {
      final response = await _apiServices.bookSlot(slotId);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<JoinCallResponse>> joinScheduledCall(int callSessionId) async {
    try {
      final response = await _apiServices.joinScheduledCall(callSessionId);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<JoinCallResponse>> leaveScheduledCall(int callSessionId) async {
    try {
      final response = await _apiServices.leaveScheduledCall(callSessionId);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<BookSlotResponse>> cancelBooking(int slotId) async {
    try {
      final response = await _apiServices.cancelBooking(slotId);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }
}
