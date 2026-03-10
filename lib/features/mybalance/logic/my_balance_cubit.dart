import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/networking/api_result.dart';
import '../data/models/transactions_response.dart';
import '../data/repo/my_balance_repo.dart';
import 'my_balance_state.dart';

class MyBalanceCubit extends Cubit<MyBalanceState> {
  final MyBalanceRepo _myBalanceRepo;

  MyBalanceCubit(this._myBalanceRepo) : super(MyBalanceInitial());

  Future<void> getBalanceData() async {
    emit(MyBalanceLoading());

    final walletResult = await _myBalanceRepo.getWallet();
    final transactionsResult = await _myBalanceRepo.getTransactions();

    if (walletResult is Success && transactionsResult is Success) {
      final walletResponse = (walletResult as Success).data;
      final transactionsResponse = (transactionsResult as Success).data;
      
      emit(MyBalanceSuccess(
        walletResponse: walletResponse,
        allTransactions: transactionsResponse.data ?? [],
        filteredTransactions: transactionsResponse.data ?? [],
      ));
    } else {
      String errorMessage = "حدث خطأ ما";
      if (walletResult is Failure) {
        errorMessage = (walletResult as Failure).error.message ?? errorMessage;
      } else if (transactionsResult is Failure) {
        errorMessage = (transactionsResult as Failure).error.message ?? errorMessage;
      }
      emit(MyBalanceError(errorMessage));
    }
  }

  void filterTransactions(String? type) {
    if (state is MyBalanceSuccess) {
      final currentState = state as MyBalanceSuccess;
      final newType = type ?? currentState.filterType;
      
      _applyFilters(currentState.allTransactions, newType, currentState.startDate, currentState.endDate);
    }
  }

  void filterByDateRange(DateTimeRange? range) {
    if (state is MyBalanceSuccess) {
      final currentState = state as MyBalanceSuccess;
      _applyFilters(currentState.allTransactions, currentState.filterType, range?.start, range?.end);
    }
  }

  void _applyFilters(List<TransactionModel> all, String? type, DateTime? start, DateTime? end) {
    if (state is MyBalanceSuccess) {
      final currentState = state as MyBalanceSuccess;
      
      List<TransactionModel> filtered = all;

      // Type Filter
      if (type != null && type != 'all') {
        filtered = filtered.where((t) => t.type == type).toList();
      }

      // Date Filter
      if (start != null && end != null) {
        filtered = filtered.where((t) {
          if (t.datetime == null) return false;
          try {
            // Updated Date parsing to handle "2026-03-10 02:13 PM" format or ISO
            String datePart = t.datetime!.split(' ').first; // Take only the date part "2026-03-10"
            final tDate = DateTime.parse(datePart);
            // Compare dates only (ignoring time)
            final startOnly = DateTime(start.year, start.month, start.day);
            final endOnly = DateTime(end.year, end.month, end.day);
            final tOnly = DateTime(tDate.year, tDate.month, tDate.day);
            
            return (tOnly.isAtSameMomentAs(startOnly) || tOnly.isAfter(startOnly)) &&
                   (tOnly.isAtSameMomentAs(endOnly) || tOnly.isBefore(endOnly));
          } catch (_) {
            return false;
          }
        }).toList();
      }

      emit(currentState.copyWith(
        filteredTransactions: filtered,
        filterType: type,
        startDate: start,
        endDate: end,
        clearDate: start == null && end == null,
      ));
    }
  }

  void clearDateFilter() {
    if (state is MyBalanceSuccess) {
      final currentState = state as MyBalanceSuccess;
      _applyFilters(currentState.allTransactions, currentState.filterType, null, null);
    }
  }

  void resetFilters() {
    if (state is MyBalanceSuccess) {
      final currentState = state as MyBalanceSuccess;
      emit(currentState.copyWith(
        filteredTransactions: currentState.allTransactions,
        filterType: 'all',
        clearDate: true,
      ));
    }
  }
}
