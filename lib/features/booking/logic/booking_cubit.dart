import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/di/dependency_injection.dart';
import 'package:wrattel/core/networking/api_error_model.dart';
import 'package:wrattel/core/networking/api_result.dart';
import 'package:wrattel/features/booking/data/models/booking_response.dart';
import 'package:wrattel/features/home/logic/home_cubit.dart';
import '../data/repo/booking_repo.dart';
import 'booking_state.dart';

class BookingCubit extends Cubit<BookingState> {
  final BookingRepo _bookingRepo;

  BookingCubit(this._bookingRepo) : super(BookingInitial());

  bool isLoaded = false;
  List<BookingModel> _upcoming = [];
  List<BookingModel> _history = [];

  List<BookingModel> get upcoming => _upcoming;
  List<BookingModel> get history => _history;

  bool _isFetchingUpcoming = false;
  bool _isFetchingHistory = false;

  Future<void> getUpcomingBookings({bool isRefresh = false}) async {
    if (_isFetchingUpcoming) return;
    _isFetchingUpcoming = true;

    if (isRefresh || _upcoming.isEmpty) {
      emit(BookingLoading());
    }

    final result = await _bookingRepo.getUpcomingBookings(page: 1, perPage: 50);
    _isFetchingUpcoming = false;

    switch (result) {
      case Success(:final data):
        _upcoming = data.data?.data ?? [];
        _upcoming.sort((a, b) {
          final timeA = _parseDateTime(a);
          final timeB = _parseDateTime(b);
          if (timeA == null) return 1;
          if (timeB == null) return -1;
          return timeA.compareTo(timeB);
        });
        isLoaded = true;
        emit(BookingSuccess(
          upcoming: _upcoming,
          history: _history,
        ));
      case Failure(:final error):
        if (_upcoming.isEmpty) {
          emit(BookingError(error));
        }
    }
  }

  Future<void> getBookingHistory({bool isRefresh = false}) async {
    if (_isFetchingHistory) return;
    _isFetchingHistory = true;

    if (isRefresh || _history.isEmpty) {
      emit(BookingLoading());
    }

    final result = await _bookingRepo.getBookingHistory(page: 1, perPage: 50);
    _isFetchingHistory = false;

    switch (result) {
      case Success(:final data):
        _history = data.data?.data ?? [];
        _history.sort((a, b) {
          final timeA = _parseDateTime(a);
          final timeB = _parseDateTime(b);
          if (timeA == null) return 1;
          if (timeB == null) return -1;
          return timeB.compareTo(timeA);
        });
        emit(BookingSuccess(
          upcoming: _upcoming,
          history: _history,
        ));
      case Failure(:final error):
        if (_history.isEmpty) {
          emit(BookingError(error));
        }
    }
  }

  Future<void> getBookings({bool isRefresh = false}) async {
    if (isRefresh) {
      emit(BookingLoading());
    }

    final results = await Future.wait([
      _bookingRepo.getUpcomingBookings(page: 1, perPage: 50),
      _bookingRepo.getBookingHistory(page: 1, perPage: 50),
    ]);

    final upcomingResult = results[0] as ApiResult<BookingUpcomingResponse>;
    final historyResult = results[1] as ApiResult<BookingHistoryResponse>;

    if (upcomingResult is Failure && historyResult is Failure) {
      emit(BookingError((upcomingResult as Failure).error));
      return;
    }

    if (upcomingResult is Success<BookingUpcomingResponse>) {
      _upcoming = upcomingResult.data.data?.data ?? [];
      _upcoming.sort((a, b) {
        final timeA = _parseDateTime(a);
        final timeB = _parseDateTime(b);
        if (timeA == null) return 1;
        if (timeB == null) return -1;
        return timeA.compareTo(timeB);
      });
    }

    if (historyResult is Success<BookingHistoryResponse>) {
      _history = historyResult.data.data?.data ?? [];
      _history.sort((a, b) {
        final timeA = _parseDateTime(a);
        final timeB = _parseDateTime(b);
        if (timeA == null) return 1;
        if (timeB == null) return -1;
        return timeB.compareTo(timeA);
      });
    }

    isLoaded = true;
    emit(BookingSuccess(
      upcoming: _upcoming,
      history: _history,
    ));
  }

  DateTime? _parseDateTime(BookingModel session) {
    final date = session.date ?? session.slotDetails?.date;
    final time = session.startTime ?? session.slotDetails?.startTime;
    if (date == null || time == null) {
      return null;
    }
    try {
      return DateTime.parse("$date $time");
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
        if (data.status == false) {
          emit(
            BookSlotError(
              ApiErrorModel(
                message: (data.message != null && data.message!.trim().isNotEmpty)
                    ? data.message
                    : 'تعذر إتمام الحجز، يرجى المحاولة مرة أخرى.',
              ),
            ),
          );
          return;
        }
        emit(BookSlotSuccess(data));
        // Refresh the bookings list after a successful booking
        await getUpcomingBookings(isRefresh: true);
        getIt<HomeCubit>().getNextSession();
      case Failure(:final error):
        emit(BookSlotError(error));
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
          teacherName: teacherName ?? data.data?.teacherName,
          teacherAvatar: teacherAvatar ?? data.data?.teacherImage,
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
        await getUpcomingBookings(isRefresh: true);
        getIt<HomeCubit>().getNextSession();
      case Failure(:final error):
        emit(BookingError(error));
    }
  }
}
