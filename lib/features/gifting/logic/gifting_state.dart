import 'package:flutter/foundation.dart';
import '../../../../core/networking/api_error_model.dart';
import '../data/models/buy_gift_response.dart';

@immutable
sealed class GiftingState {
  const GiftingState();
}

final class GiftingInitial extends GiftingState {
  const GiftingInitial();
}

final class BuyGiftLoading extends GiftingState {
  const BuyGiftLoading();
}

final class BuyGiftSuccess extends GiftingState {
  final BuyGiftResponse response;
  const BuyGiftSuccess(this.response);
}

final class BuyGiftError extends GiftingState {
  final ApiErrorModel error;
  const BuyGiftError(this.error);
}
