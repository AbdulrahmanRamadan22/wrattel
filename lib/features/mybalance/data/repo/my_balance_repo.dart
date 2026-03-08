import '../../../../core/networking/api_error_handler.dart';
import '../../../../core/networking/api_result.dart';
import '../../../../core/networking/api_services.dart';
import '../models/transactions_response.dart';
import '../models/wallet_response.dart';

class MyBalanceRepo {
  final ApiServices _apiServices;

  MyBalanceRepo(this._apiServices);

  Future<ApiResult<WalletResponse>> getWallet() async {
    try {
      final response = await _apiServices.getWallet();
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<TransactionsResponse>> getTransactions() async {
    try {
      final response = await _apiServices.getTransactions();
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }
}
