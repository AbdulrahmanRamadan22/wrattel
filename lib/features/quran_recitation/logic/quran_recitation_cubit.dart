import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repo/quran_recitation_repo.dart';
import 'quran_recitation_state.dart';
import '../../home/data/models/available_sessions_response.dart';
import '../../../../core/networking/api_result.dart';

class QuranRecitationCubit extends Cubit<QuranRecitationState> {
  final QuranRecitationRepo _repo;

  QuranRecitationCubit(this._repo) : super(QuranRecitationInitial());

  List<SessionModel> sessions = [];
  bool isLoaded = false;
  int? lastJoinedSessionId;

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
}
