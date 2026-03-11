import '../../../../../core/networking/api_error_model.dart';
import '../data/models/calls_response.dart';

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
  final List<CallModel> calls;
  final bool hasMore;
  const CallsSuccess(this.calls, {this.hasMore = false});
}

final class CallsError extends CallsState {
  final ApiErrorModel errorModel;
  const CallsError(this.errorModel);
}
