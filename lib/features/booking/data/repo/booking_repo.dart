import 'package:wrattel/core/networking/api_error_handler.dart';
import 'package:wrattel/core/networking/api_result.dart';
import 'package:wrattel/core/networking/api_services.dart';
import '../models/booking_response.dart';

class BookingRepo {
  final ApiServices _apiServices;

  BookingRepo(this._apiServices);

  Future<ApiResult<BookingResponse>> getMyBookings({
    required int page,
    int perPage = 15,
  }) async {
    try {
      final response = await _apiServices.getMyBookings(page, perPage);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }
}
