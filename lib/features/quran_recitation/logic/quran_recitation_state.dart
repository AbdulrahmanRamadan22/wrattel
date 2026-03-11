import '../../home/data/models/available_sessions_response.dart';
import '../../home/data/models/join_session_response.dart';
import '../../home/data/models/leave_session_response.dart';
import '../data/models/session_history_response.dart';
import '../../../../core/networking/api_error_model.dart';

abstract class QuranRecitationState {
  const QuranRecitationState();
}

class QuranRecitationInitial extends QuranRecitationState {}

class GetSessionsLoading extends QuranRecitationState {}
class GetSessionsSuccess extends QuranRecitationState {
  final List<SessionModel> sessions;
  const GetSessionsSuccess(this.sessions);
}
class GetSessionsFailure extends QuranRecitationState {
  final ApiErrorModel error;
  const GetSessionsFailure(this.error);
}

class JoinSessionLoading extends QuranRecitationState {}
class JoinSessionSuccess extends QuranRecitationState {
  final JoinSessionResponse response;
  final List<SessionModel> sessions;
  const JoinSessionSuccess(this.response, this.sessions);
}
class JoinSessionFailure extends QuranRecitationState {
  final ApiErrorModel error;
  const JoinSessionFailure(this.error);
}

class LeaveSessionLoading extends QuranRecitationState {}
class LeaveSessionSuccess extends QuranRecitationState {
  final LeaveSessionResponse response;
  final List<SessionModel> sessions;
  const LeaveSessionSuccess(this.response, this.sessions);
}
class LeaveSessionFailure extends QuranRecitationState {
  final ApiErrorModel error;
  const LeaveSessionFailure(this.error);
}

class GetSessionHistoryLoading extends QuranRecitationState {}
class GetSessionHistoryPaginationLoading extends QuranRecitationState {}
class GetSessionHistorySuccess extends QuranRecitationState {
  final List<SessionHistoryModel> history;
  const GetSessionHistorySuccess(this.history);
}
class GetSessionHistoryFailure extends QuranRecitationState {
  final ApiErrorModel error;
  const GetSessionHistoryFailure(this.error);
}
class GetSessionHistoryPaginationFailure extends QuranRecitationState {
  final ApiErrorModel error;
  const GetSessionHistoryPaginationFailure(this.error);
}
