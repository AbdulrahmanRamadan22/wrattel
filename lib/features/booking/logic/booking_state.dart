import 'package:wrattel/core/networking/api_error_model.dart';
import '../data/models/booking_response.dart';

abstract class BookingState {}

class BookingInitial extends BookingState {}

class BookingLoading extends BookingState {}

class BookingSuccess extends BookingState {
  final List<BookingModel> bookings;
  final int currentPage;
  final bool hasMore;

  BookingSuccess({
    required this.bookings,
    this.currentPage = 1,
    this.hasMore = false,
  });
}

class BookingError extends BookingState {
  final ApiErrorModel errorModel;
  BookingError(this.errorModel);
}
