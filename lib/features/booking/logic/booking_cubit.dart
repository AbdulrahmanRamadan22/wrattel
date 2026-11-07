import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/di/dependency_injection.dart';
import 'package:wrattel/core/networking/api_result.dart';
import 'package:wrattel/features/booking/data/models/booking_response.dart';
import 'package:wrattel/features/home/logic/home_cubit.dart';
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

    final result = await _bookingRepo.getMyBookings();

    switch (result) {
      case Success(:final data):
        final upcoming = data.data?.upcoming ?? [];
        final history = data.data?.history ?? [];

        // Sort upcoming: Closest first (Ascending)
        upcoming.sort((a, b) {
          final timeA = _parseDateTime(a);
          final timeB = _parseDateTime(b);
          if (timeA == null) return 1;
          if (timeB == null) return -1;
          return timeA.compareTo(timeB);
        });

        // Sort history: Most recent first (Descending)
        history.sort((a, b) {
          final timeA = _parseDateTime(a);
          final timeB = _parseDateTime(b);
          if (timeA == null) return 1;
          if (timeB == null) return -1;
          return timeB.compareTo(timeA);
        });

        isLoaded = true;
        emit(BookingSuccess(
          upcoming: upcoming,
          history: history,
        ));
      case Failure(:final error):
        emit(BookingError(error));
    }
  }

  DateTime? _parseDateTime(BookingModel session) {
    if (session.slotDetails?.date == null ||
        session.slotDetails?.startTime == null) {
      return null;
    }
    try {
      return DateTime.parse(
          "${session.slotDetails!.date} ${session.slotDetails!.startTime}");
    } catch (e) {
      return null;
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
          teacherId: teacherId,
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
        // Refresh the bookings list after a successful booking
        await getBookings(isRefresh: true);
        getIt<HomeCubit>().getNextSession();
      case Failure(:final error):
        emit(BookingError(error));
    }
  }

  Future<void> joinScheduledCall({
    required int callSessionId,
    int? teacherId,
    String? teacherName,
    String? teacherAvatar,
  }) async {
    emit(JoinCallLoading());

    final result = await _bookingRepo.joinScheduledCall(callSessionId);

    switch (result) {
      case Success(:final data):
        emit(JoinCallSuccess(
          response: data,
          bookingId: callSessionId,
          teacherId: teacherId,
          teacherName: teacherName,
          teacherAvatar: teacherAvatar,
        ));
      case Failure(:final error):
        emit(BookingError(error));
    }
  }

  Future<void> leaveScheduledCall(int callSessionId) async {
    emit(LeaveCallLoading());

    final result = await _bookingRepo.leaveScheduledCall(callSessionId);

    switch (result) {
      case Success():
        emit(LeaveCallSuccess());
      case Failure(:final error):
        emit(BookingError(error));
    }
  }

  Future<void> cancelBooking(int slotId) async {
    emit(CancelBookingLoading());

    final result = await _bookingRepo.cancelBooking(slotId);

    switch (result) {
      case Success(:final data):
        emit(CancelBookingSuccess(data));
        // Refresh the bookings list after a successful cancellation
        await getBookings(isRefresh: true);
        getIt<HomeCubit>().getNextSession();
      case Failure(:final error):
        emit(BookingError(error));
    }
  }
}
