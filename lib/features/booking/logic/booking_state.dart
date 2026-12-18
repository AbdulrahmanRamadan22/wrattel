import 'package:wrattel/core/networking/api_error_model.dart';
import '../data/models/booking_response.dart';
import '../data/models/join_call_response.dart';
import '../data/models/teacher_availability_response.dart';
import '../data/models/book_slot_response.dart';

abstract class BookingState {}

class BookingInitial extends BookingState {}

class BookingLoading extends BookingState {}

// My Bookings Fetch
class BookingSuccess extends BookingState {
  final List<BookingModel> upcoming;
  final List<BookingModel> history;

  BookingSuccess({
    required this.upcoming,
    required this.history,
  });
}

// Teacher Slots Fetch
class TeacherSlotsLoading extends BookingState {}

class TeacherSlotsSuccess extends BookingState {
  final int teacherId;
  final Map<String, List<Slot>> calendar;
  final AvailabilityPagination? pagination;

  TeacherSlotsSuccess({
    required this.teacherId,
    required this.calendar,
    this.pagination,
  });
}

class TeacherSlotsError extends BookingState {
  final ApiErrorModel errorModel;
  TeacherSlotsError(this.errorModel);
}

// Booking Action
class BookSlotLoading extends BookingState {}

class BookSlotSuccess extends BookingState {
  final BookSlotResponse response;
  BookSlotSuccess(this.response);
}

class BookSlotError extends BookingState {
  final ApiErrorModel errorModel;
  BookSlotError(this.errorModel);
}

// Cancel Booking Action
class CancelBookingLoading extends BookingState {}

class CancelBookingSuccess extends BookingState {
  final BookSlotResponse response;
  CancelBookingSuccess(this.response);
}

// Join Call Action
class JoinCallLoading extends BookingState {}

class JoinCallSuccess extends BookingState {
  final JoinCallResponse response;
  final int? bookingId;
  final int? teacherId;
  final String? teacherName;
  final String? teacherAvatar;
  JoinCallSuccess({
    required this.response,
    this.bookingId,
    this.teacherId,
    this.teacherName,
    this.teacherAvatar,
  });
}

// Leave Scheduled Call Action
class LeaveCallLoading extends BookingState {}

class LeaveCallSuccess extends BookingState {}

class BookingError extends BookingState {
  final ApiErrorModel errorModel;
  BookingError(this.errorModel);
}
