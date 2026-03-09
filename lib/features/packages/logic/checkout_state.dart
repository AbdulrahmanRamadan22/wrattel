import '../data/models/coupon_response.dart';
import '../data/models/buy_package_response.dart';

abstract class CheckoutState {
  const CheckoutState();
}

class CheckoutInitial extends CheckoutState {
  const CheckoutInitial();
}

class ApplyCouponLoading extends CheckoutState {
  const ApplyCouponLoading();
}

class ApplyCouponSuccess extends CheckoutState {
  final CouponResponse couponResponse;
  const ApplyCouponSuccess(this.couponResponse);
}

class ApplyCouponError extends CheckoutState {
  final String message;
  const ApplyCouponError(this.message);
}

class BuyPackageLoading extends CheckoutState {
  const BuyPackageLoading();
}

class BuyPackageSuccess extends CheckoutState {
  final BuyPackageResponse buyPackageResponse;
  const BuyPackageSuccess(this.buyPackageResponse);
}

class BuyPackageError extends CheckoutState {
  final String message;
  const BuyPackageError(this.message);
}
