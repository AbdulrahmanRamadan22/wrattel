import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/networking/api_result.dart';
import '../data/models/coupon_response.dart';
import '../data/models/buy_package_response.dart';
import '../data/models/buy_package_request.dart';
import '../data/repos/packages_repo.dart';
import 'checkout_state.dart';

class CheckoutCubit extends Cubit<CheckoutState> {
  final PackagesRepo _packagesRepo;

  CheckoutCubit(this._packagesRepo) : super(const CheckoutInitial());

  Future<void> applyCoupon(int packageId, String coupon) async {
    emit(const ApplyCouponLoading());
    
    final result = await _packagesRepo.applyCoupon(packageId, coupon);

    if (result is Success<CouponResponse>) {
      emit(ApplyCouponSuccess(result.data));
    } else if (result is Failure) {
      emit(ApplyCouponError((result as Failure).error.message ?? 'حدث خطأ ما'));
    }
  }

  Future<void> buyPackage(int packageId, String? coupon) async {
    emit(const BuyPackageLoading());
    
    final result = await _packagesRepo.buyPackage(
      BuyPackageRequest(packageId: packageId, couponCode: coupon),
    );

    if (result is Success<BuyPackageResponse>) {
      emit(BuyPackageSuccess(result.data));
    } else if (result is Failure) {
      emit(BuyPackageError((result as Failure).error.message ?? 'حدث خطأ ما'));
    }
  }
}
