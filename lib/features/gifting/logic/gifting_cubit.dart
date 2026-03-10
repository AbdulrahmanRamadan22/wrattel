import 'package:flutter_bloc/flutter_bloc.dart';
import '../../packages/data/repos/packages_repo.dart';
import '../data/models/buy_gift_request.dart';
import '../../../../core/networking/api_result.dart';
import 'gifting_state.dart';

class GiftingCubit extends Cubit<GiftingState> {
  final PackagesRepo _packagesRepo;

  GiftingCubit(this._packagesRepo) : super(const GiftingInitial());

  Future<void> buyGift({
    required int packageId,
    required String recipientName,
    required String occasion,
    String? message,
  }) async {
    emit(const BuyGiftLoading());

    final request = BuyGiftRequest(
      packageId: packageId,
      recipientName: recipientName,
      occasion: occasion,
      message: message,
    );

    final result = await _packagesRepo.buyGift(request);

    if (result is Success) {
      emit(BuyGiftSuccess((result as Success).data));
    } else if (result is Failure) {
      emit(BuyGiftError((result as Failure).error));
    }
  }
}
