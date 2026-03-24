import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/networking/api_result.dart';
import '../../booking/data/repo/booking_repo.dart';
import '../../quran_recitation/data/repo/quran_recitation_repo.dart';
import '../data/models/unified_session.dart';
import '../data/repo/calls_repo.dart';
import 'calls_state.dart';

class CallsCubit extends Cubit<CallsState> {
  final CallsRepo _callsRepo;
  final BookingRepo _bookingRepo;
  final QuranRecitationRepo _quranRepo;

  CallsCubit(this._callsRepo, this._bookingRepo, this._quranRepo) : super(const CallsInitial());

  List<UnifiedSession> allSessions = [];
  int currentCallsPage = 1;
  int currentMaqraPage = 1;
  bool isFetchingMore = false;
  bool hasMoreCalls = true;
  bool hasMoreMaqra = true;

  Future<void> getCalls({bool isRefresh = false}) async {
    if (isRefresh) {
      currentCallsPage = 1;
      currentMaqraPage = 1;
      allSessions.clear();
      hasMoreCalls = true;
      hasMoreMaqra = true;
      emit(const CallsLoading());
    } else if (state is! CallsSuccess) {
      emit(const CallsLoading());
    }

    // Parallel fetching for initial or refresh
    final results = await Future.wait([
      _callsRepo.getCalls(currentCallsPage),
      _bookingRepo.getMyBookings(page: 1, perPage: 100), // Get a batch of bookings history
      _quranRepo.getSessionHistory(currentMaqraPage),
    ]);

    final List<UnifiedSession> newSessions = [];

    // 1. Process Private Calls
    final callsResult = results[0] as ApiResult;
    if (callsResult is Success) {
      final data = callsResult.data.data?.data ?? [];
      newSessions.addAll(data.map((c) => UnifiedSession(
        id: 'c_${c.id}',
        title: 'جلسة خاصة',
        teacherName: c.teacherName,
        date: c.startedAt ?? c.createdAt,
        duration: c.durationMinutes,
        recordingUrl: c.recordingUrl,
        type: SessionType.private,
        isRated: c.isRated ?? false,
        rating: c.ratingStars,
        status: c.status,
      )));
      hasMoreCalls = callsResult.data.data?.nextPageUrl != null;
      if (hasMoreCalls) currentCallsPage++;
    }

    // 2. Process Bookings History
    final bookingsResult = results[1] as ApiResult;
    if (bookingsResult is Success) {
      final history = bookingsResult.data.data?.history ?? [];
      newSessions.addAll(history.map((b) => UnifiedSession(
        id: 'b_${b.bookingId}',
        title: 'حجز موعد',
        teacherName: b.teacher?.name,
        teacherPhoto: b.teacher?.photo,
        date: '${b.slotDetails?.date} ${b.slotDetails?.startTime}',
        duration: 30, // Default duration for slots
        recordingUrl: b.sessionRecord?.recordingUrl,
        type: SessionType.booked,
        status: b.status,
      )));
    }

    // 3. Process Maqra History
    final maqraResult = results[2] as ApiResult;
    if (maqraResult is Success) {
      final history = maqraResult.data.data?.data ?? [];
      newSessions.addAll(history.map((s) => UnifiedSession(
        id: 's_${s.id}',
        title: s.title ?? 'مقراة جماعية',
        teacherName: s.teacherName,
        teacherPhoto: s.teacherAvatar,
        date: s.startAt,
        duration: s.myAttendance?.durationMinutes,
        recordingUrl: s.recordingUrl,
        type: SessionType.maqra,
      )));
      hasMoreMaqra = maqraResult.data.data?.nextPageUrl != null;
      if (hasMoreMaqra) currentMaqraPage++;
    }

    allSessions = newSessions;
    _sortSessions();
    
    emit(CallsSuccess(List.from(allSessions), hasMore: hasMoreCalls || hasMoreMaqra));
  }

  void _sortSessions() {
    allSessions.sort((a, b) {
      final dateA = DateTime.tryParse(a.date ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
      final dateB = DateTime.tryParse(b.date ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
      return dateB.compareTo(dateA); // Newest first
    });
  }

  Future<void> loadMore() async {
    if (isFetchingMore) return;
    isFetchingMore = true;

    // For simplicity, we load more from calls and maqra if available
    final List<Future<ApiResult>> futures = [];
    if (hasMoreCalls) futures.add(_callsRepo.getCalls(currentCallsPage));
    if (hasMoreMaqra) futures.add(_quranRepo.getSessionHistory(currentMaqraPage));

    if (futures.isEmpty) {
      isFetchingMore = false;
      return;
    }

    final results = await Future.wait(futures);
    int resultIdx = 0;

    if (hasMoreCalls) {
      final result = results[resultIdx++];
      if (result is Success) {
        final data = result.data.data?.data ?? [];
        allSessions.addAll(data.map((c) => UnifiedSession(
          id: 'c_${c.id}',
          title: 'جلسة خاصة',
          teacherName: c.teacherName,
          date: c.startedAt ?? c.createdAt,
          duration: c.durationMinutes,
          recordingUrl: c.recordingUrl,
          type: SessionType.private,
          isRated: c.isRated ?? false,
          rating: c.ratingStars,
          status: c.status,
        )));
        hasMoreCalls = result.data.data?.nextPageUrl != null;
        if (hasMoreCalls) currentCallsPage++;
      }
    }

    if (hasMoreMaqra) {
      final result = results[resultIdx++];
      if (result is Success) {
        final data = result.data.data?.data ?? [];
        allSessions.addAll(data.map((s) => UnifiedSession(
          id: 's_${s.id}',
          title: s.title ?? 'مقراة جماعية',
          teacherName: s.teacherName,
          teacherPhoto: s.teacherAvatar,
          date: s.startAt,
          duration: s.myAttendance?.durationMinutes,
          recordingUrl: s.recordingUrl,
          type: SessionType.maqra,
        )));
        hasMoreMaqra = result.data.data?.nextPageUrl != null;
        if (hasMoreMaqra) currentMaqraPage++;
      }
    }

    _sortSessions();
    emit(CallsSuccess(List.from(allSessions), hasMore: hasMoreCalls || hasMoreMaqra));
    isFetchingMore = false;
  }
}
