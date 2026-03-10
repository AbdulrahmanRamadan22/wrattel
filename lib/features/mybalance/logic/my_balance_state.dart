import '../data/models/transactions_response.dart';
import '../data/models/wallet_response.dart';

abstract class MyBalanceState {}

class MyBalanceInitial extends MyBalanceState {}

class MyBalanceLoading extends MyBalanceState {}

class MyBalanceSuccess extends MyBalanceState {
  final WalletResponse walletResponse;
  final List<TransactionModel> allTransactions;
  final List<TransactionModel> filteredTransactions;
  final String? filterType;
  final DateTime? startDate;
  final DateTime? endDate;

  MyBalanceSuccess({
    required this.walletResponse,
    required this.allTransactions,
    required this.filteredTransactions,
    this.filterType,
    this.startDate,
    this.endDate,
  });

  MyBalanceSuccess copyWith({
    WalletResponse? walletResponse,
    List<TransactionModel>? allTransactions,
    List<TransactionModel>? filteredTransactions,
    String? filterType,
    DateTime? startDate,
    bool clearDate = false,
    DateTime? endDate,
  }) {
    return MyBalanceSuccess(
      walletResponse: walletResponse ?? this.walletResponse,
      allTransactions: allTransactions ?? this.allTransactions,
      filteredTransactions: filteredTransactions ?? this.filteredTransactions,
      filterType: filterType ?? this.filterType,
      startDate: clearDate ? null : (startDate ?? this.startDate),
      endDate: clearDate ? null : (endDate ?? this.endDate),
    );
  }
}

class MyBalanceError extends MyBalanceState {
  final String message;
  MyBalanceError(this.message);
}
