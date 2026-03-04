import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/networking/api_result.dart';
import '../data/repo/booking_repo.dart';
import 'booking_state.dart';

class BookingCubit extends Cubit<BookingState> {
  final BookingRepo _bookingRepo;

  BookingCubit(this._bookingRepo) : super(BookingInitial());

  bool isLoaded = false;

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
          isLoaded = true;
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

  Future<void> getTeacherAvailableSlots({
    required int teacherId,
    int page = 1,
  }) async {
    emit(TeacherSlotsLoading());

    final result = await _bookingRepo.getTeacherAvailableSlots(
      teacherId: teacherId,
      page: page,
    );

    switch (result) {
      case Success(:final data):
        emit(TeacherSlotsSuccess(
          calendar: data.data?.calendar ?? {},
          pagination: data.data?.pagination,
        ));
      case Failure(:final error):
        emit(TeacherSlotsError(error));
    }
  }

  Future<void> bookSlot(int slotId) async {
    emit(BookSlotLoading());

    final result = await _bookingRepo.bookSlot(slotId);

    switch (result) {
      case Success(:final data):
        emit(BookSlotSuccess(data));
      case Failure(:final error):
        emit(BookingError(error));
    }
  }

  Future<void> joinScheduledCall(int callSessionId) async {
    emit(JoinCallLoading());

    final result = await _bookingRepo.joinScheduledCall(callSessionId);

    switch (result) {
      case Success(:final data):
        emit(JoinCallSuccess(data));
      case Failure(:final error):
        emit(BookingError(error));
    }
  }
}
