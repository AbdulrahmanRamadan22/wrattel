import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repo/quran_recitation_repo.dart';
import 'quran_recitation_state.dart';
import '../data/models/session_history_response.dart';
import '../../home/data/models/available_sessions_response.dart';
import '../../../../core/networking/api_result.dart';

class QuranRecitationCubit extends Cubit<QuranRecitationState> {
  final QuranRecitationRepo _repo;

  QuranRecitationCubit(this._repo) : super(QuranRecitationInitial());

  List<SessionModel> sessions = [];
  bool isLoaded = false;
  int? lastJoinedSessionId;

  // History State
  List<SessionHistoryModel> sessionHistory = [];
  bool isHistoryLoaded = false;
  int currentHistoryPage = 1;
  bool isHistoryLoadingMore = false;
  bool hasReachedEndOfHistory = false;

  Future<void> getSessions({bool isRefresh = false}) async {
    if (!isRefresh && isLoaded) return;
    
    emit(GetSessionsLoading());
    final result = await _repo.getAvailableSessions();

    switch (result) {
      case Success(data: final response):
        sessions = response.data?.data ?? [];
        isLoaded = true;
        emit(GetSessionsSuccess(sessions));
      case Failure(error: final error):
        isLoaded = true;
        emit(GetSessionsFailure(error));
    }
  }

  Future<void> joinSession(int id) async {
    lastJoinedSessionId = id;
    emit(JoinSessionLoading());

    final result = await _repo.joinSession(id);

    switch (result) {
      case Success(data: final response):
        emit(JoinSessionSuccess(response, sessions));
      case Failure(error: final error):
        emit(JoinSessionFailure(error));
    }
  }

  Future<void> leaveSession(int id) async {
    emit(LeaveSessionLoading());

    final result = await _repo.leaveSession(id);

    switch (result) {
      case Success(data: final response):
        emit(LeaveSessionSuccess(response, sessions));
        getSessions(isRefresh: true);
      case Failure(error: final error):
        emit(LeaveSessionFailure(error));
    }
  }

  Future<void> getSessionHistory({bool isRefresh = false}) async {
    if (isRefresh) {
      currentHistoryPage = 1;
      hasReachedEndOfHistory = false;
      isHistoryLoadingMore = false;
    } else if (hasReachedEndOfHistory || isHistoryLoadingMore) {
      return;
    }

    if (currentHistoryPage == 1) {
      emit(GetSessionHistoryLoading());
    } else {
      isHistoryLoadingMore = true;
      emit(GetSessionHistoryPaginationLoading());
    }

    final result = await _repo.getSessionHistory(currentHistoryPage);

    switch (result) {
      case Success(data: final response):
        final newHistory = response.data?.data ?? [];
        if (currentHistoryPage == 1) {
          sessionHistory = newHistory;
        } else {
          sessionHistory.addAll(newHistory);
        }

        isHistoryLoaded = true;
        isHistoryLoadingMore = false;
        
        // Simple pagination check
        hasReachedEndOfHistory = newHistory.isEmpty || response.data?.nextPageUrl == null;
        if (!hasReachedEndOfHistory) {
          currentHistoryPage++;
        }

        emit(GetSessionHistorySuccess(sessionHistory));
      case Failure(error: final error):
        isHistoryLoadingMore = false;
        if (currentHistoryPage == 1) {
          emit(GetSessionHistoryFailure(error));
        } else {
          emit(GetSessionHistoryPaginationFailure(error));
        }
    }
  }
}
