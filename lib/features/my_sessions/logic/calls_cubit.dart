import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/networking/api_result.dart';
import '../../booking/data/repo/booking_repo.dart';
import '../../quran_recitation/data/repo/quran_recitation_repo.dart';
import '../data/models/unified_session.dart';
import '../data/repo/calls_repo.dart';
import '../data/models/calls_response.dart';
import '../../booking/data/models/booking_response.dart';
import '../../quran_recitation/data/models/session_history_response.dart';
import '../../../../../core/networking/api_constants.dart';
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

    // Launch fetches in parallel without blocking each other
    _callsRepo.getCalls(currentCallsPage).then(_handleCallsResponse);
    _bookingRepo.getBookingHistory(page: 1, perPage: 20).then(_handleBookingsResponse);
    _quranRepo.getSessionHistory(currentMaqraPage).then(_handleMaqraResponse);
  }

  void _handleCallsResponse(ApiResult<CallsResponse> result) {
    if (result is Success<CallsResponse>) {
      final data = result.data.data?.data ?? [];
      final List<UnifiedSession> sessions = data.map<UnifiedSession>((c) => UnifiedSession(
        id: 'c_${c.id}',
        rawId: c.id,
        title: 'جلسة خاصة',
        teacherName: c.teacherName,
        date: c.startedAt ?? c.createdAt,
        duration: c.durationMinutes,
        recordingUrl: _normalizeUrl(c.recordingUrl),
        type: SessionType.private,
        isRated: c.isRated ?? false,
        rating: c.ratingStars,
        status: c.status,
        isReported: c.isReported ?? false,
      )).toList();
      
      _updateUnifiedSessions(sessions);
      hasMoreCalls = result.data.data?.nextPageUrl != null;
      if (hasMoreCalls) currentCallsPage++;
    }
  }

  void _handleBookingsResponse(ApiResult<BookingHistoryResponse> result) {
    if (result is Success<BookingHistoryResponse>) {
      final history = result.data.data?.data ?? [];
      final List<UnifiedSession> sessions = history.map<UnifiedSession>((b) => UnifiedSession(
        id: 'b_${b.bookingId}',
        rawId: b.bookingId,
        title: 'حجز موعد',
        teacherName: b.teacherName ?? b.teacher?.name,
        teacherPhoto: b.teacherPhoto ?? b.teacherImageUrl ?? b.teacher?.photo,
        date: '${b.date ?? b.slotDetails?.date ?? ''} ${b.time ?? b.slotDetails?.startTime ?? ''}',
        duration: b.duration is int ? b.duration as int : (int.tryParse(b.duration?.toString() ?? '') ?? 30),
        recordingUrl: _normalizeUrl(b.recordingUrl ?? b.sessionRecord?.recordingUrl),
        type: SessionType.booked,
        status: b.status,
        isReported: b.isReported ?? false,
      )).toList();

      _updateUnifiedSessions(sessions);
      // Note: Bookings history currently doesn't have explicit pagination in this cubit's flow
    }
  }

  void _handleMaqraResponse(ApiResult<SessionHistoryResponse> result) {
    if (result is Success<SessionHistoryResponse>) {
      final history = result.data.data?.data ?? [];
      final List<UnifiedSession> sessions = history.map<UnifiedSession>((s) => UnifiedSession(
        id: 's_${s.id}',
        rawId: s.id,
        title: s.title ?? 'مقرأة جماعية',
        teacherName: s.teacherName,
        teacherPhoto: s.teacherAvatar,
        date: s.startAt,
        duration: s.myAttendance?.durationMinutes,
        recordingUrl: _normalizeUrl(s.recordingUrl),
        type: SessionType.maqra,
      )).toList();

      _updateUnifiedSessions(sessions);
      hasMoreMaqra = result.data.data?.nextPageUrl != null;
      if (hasMoreMaqra) currentMaqraPage++;
    }
  }

  void _updateUnifiedSessions(List<UnifiedSession> newBatch) {
    // Add only unique sessions by ID
    for (var session in newBatch) {
      if (!allSessions.any((existing) => existing.id == session.id)) {
        allSessions.add(session);
      }
    }
    
    _sortSessions();
    emit(CallsSuccess(
      List.from(allSessions), 
      hasMore: hasMoreCalls || hasMoreMaqra,
      isLoadingMore: false,
    ));
  }

  String? _normalizeUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('http')) return url;
    return '${ApiConstant.storageBaseUrl}$url';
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
    
    // Emit loading more state
    if (state is CallsSuccess) {
      final currentState = state as CallsSuccess;
      emit(CallsSuccess(
        currentState.calls,
        hasMore: currentState.hasMore,
        isLoadingMore: true,
      ));
    }

    final List<Future> futures = [];
    if (hasMoreCalls) {
      futures.add(_callsRepo.getCalls(currentCallsPage).then(_handleCallsResponse));
    }
    if (hasMoreMaqra) {
      futures.add(_quranRepo.getSessionHistory(currentMaqraPage).then(_handleMaqraResponse));
    }

    if (futures.isEmpty) {
      isFetchingMore = false;
      if (state is CallsSuccess) {
        final currentState = state as CallsSuccess;
        emit(CallsSuccess(
          currentState.calls,
          hasMore: false,
          isLoadingMore: false,
        ));
      }
      return;
    }

    await Future.wait(futures);
    isFetchingMore = false;
  }
}
