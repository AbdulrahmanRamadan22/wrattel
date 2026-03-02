import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/networking/api_result.dart';
import '../data/repo/booking_repo.dart';
import 'booking_state.dart';

class BookingCubit extends Cubit<BookingState> {
  final BookingRepo _bookingRepo;

  BookingCubit(this._bookingRepo) : super(BookingInitial());

  Future<void> getBookings({bool isRefresh = false}) async {
    if (isRefresh) {
      emit(BookingLoading());
    }

    final currentState = state;
    int page = 1;
    if (currentState is BookingSuccess && !isRefresh) {
      page = currentState.currentPage + 1;
    }

    final result = await _bookingRepo.getMyBookings(page: page);

    switch (result) {
      case Success(:final data):
        final newBookings = data.data?.data ?? [];
        final currentPage = data.data?.currentPage ?? 1;
        final lastPage = data.data?.lastPage ?? 1;

        if (currentState is BookingSuccess && !isRefresh) {
          emit(BookingSuccess(
            bookings: currentState.bookings + newBookings,
            currentPage: currentPage,
            hasMore: currentPage < lastPage,
          ));
        } else {
          emit(BookingSuccess(
            bookings: newBookings,
            currentPage: currentPage,
            hasMore: currentPage < lastPage,
          ));
        }
      case Failure(:final error):
        emit(BookingError(error));
    }
  }
}
