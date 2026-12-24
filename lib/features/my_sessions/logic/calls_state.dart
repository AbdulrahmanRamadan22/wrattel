import '../../../../../core/networking/api_error_model.dart';
import '../data/models/unified_session.dart';

sealed class CallsState {
  const CallsState();
}

final class CallsInitial extends CallsState {
  const CallsInitial();
}

final class CallsLoading extends CallsState {
  final int tabIndex;
  const CallsLoading({this.tabIndex = 0});
}

class SessionsTabSnapshot {
  final List<UnifiedSession> sessions;
  final int totalSessions;
  final double averageRating;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isLoaded;

  const SessionsTabSnapshot({
    this.sessions = const [],
    this.totalSessions = 0,
    this.averageRating = 0.0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isLoaded = false,
  });
}

final class CallsSuccess extends CallsState {
  final Map<int, SessionsTabSnapshot> tabs;
  final String? loadMoreError;
  final int loadMoreErrorId;

  const CallsSuccess({
    required this.tabs,
    this.loadMoreError,
    this.loadMoreErrorId = 0,
  });

  SessionsTabSnapshot snapshotForTab(int tabIndex) =>
      tabs[tabIndex] ?? const SessionsTabSnapshot();
}

final class CallsError extends CallsState {
  final ApiErrorModel errorModel;
  final int tabIndex;
  const CallsError(this.errorModel, {this.tabIndex = 0});
}
