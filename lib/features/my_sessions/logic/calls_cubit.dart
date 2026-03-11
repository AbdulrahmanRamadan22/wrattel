import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/networking/api_result.dart';
import '../data/models/calls_response.dart';
import '../data/repo/calls_repo.dart';
import 'calls_state.dart';

class CallsCubit extends Cubit<CallsState> {
  final CallsRepo _callsRepo;

  CallsCubit(this._callsRepo) : super(const CallsInitial());

  List<CallModel> allCalls = [];
  int currentPage = 1;
  bool isFetchingMore = false;

  Future<void> getCalls({bool isRefresh = false}) async {
    if (isRefresh) {
      currentPage = 1;
      allCalls.clear();
      emit(const CallsLoading());
    } else if (state is! CallsSuccess) {
      emit(const CallsLoading());
    }

    final result = await _callsRepo.getCalls(currentPage);

    switch (result) {
      case Success(data: final response):
        final calls = response.data?.data ?? [];
        if (isRefresh) {
          allCalls = calls;
        } else {
          allCalls.addAll(calls);
        }
        
        final hasMore = response.data?.nextPageUrl != null;
        emit(CallsSuccess(List.from(allCalls), hasMore: hasMore));
        
        if (hasMore) {
          currentPage++;
        }
      case Failure(error: final error):
        emit(CallsError(error));
    }
  }

  Future<void> loadMore() async {
    if (isFetchingMore || state is! CallsSuccess) return;
    
    final currentState = state as CallsSuccess;
    if (!currentState.hasMore) return;

    isFetchingMore = true;
    final result = await _callsRepo.getCalls(currentPage);

    switch (result) {
      case Success(data: final response):
        final calls = response.data?.data ?? [];
        allCalls.addAll(calls);
        final hasMore = response.data?.nextPageUrl != null;
        emit(CallsSuccess(List.from(allCalls), hasMore: hasMore));
        if (hasMore) {
          currentPage++;
        }
      case Failure(error: final error):
        // We might not want to emit full error state for load more, maybe a snackbar?
        // For now, just keep the current success state
        break;
    }
    isFetchingMore = false;
  }
}
