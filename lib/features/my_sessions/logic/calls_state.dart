import '../../../../../core/networking/api_error_model.dart';
import '../data/models/unified_session.dart';

sealed class CallsState {
  const CallsState();
}

final class CallsInitial extends CallsState {
  const CallsInitial();
}

final class CallsLoading extends CallsState {
  const CallsLoading();
}

final class CallsSuccess extends CallsState {
  final List<UnifiedSession> calls;
  final bool hasMore;
  final bool isLoadingMore;
  const CallsSuccess(this.calls, {this.hasMore = false, this.isLoadingMore = false});
}

final class CallsError extends CallsState {
  final ApiErrorModel errorModel;
  const CallsError(this.errorModel);
}
