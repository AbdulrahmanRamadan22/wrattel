import '../../../../core/networking/api_error_handler.dart';
import '../../../../core/networking/api_result.dart';
import '../../../../core/networking/api_services.dart';
import '../../../home/data/models/ads_response.dart';
import '../models/coupon_response.dart';
import '../models/package_plan.dart';
import '../models/buy_package_response.dart';
import '../models/buy_package_request.dart';
import '../../../gifting/data/models/buy_gift_request.dart';
import '../../../gifting/data/models/buy_gift_response.dart';

class PackagesRepo {
  final ApiServices _apiServices;

  const PackagesRepo(this._apiServices);

  Future<ApiResult<List<PackagePlan>>> getPackages({int page = 1, int perPage = 10}) async {
    try {
      final response = await _apiServices.getPackages(page, perPage);
      return Success(response.packages.data);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<AdsResponse>> getAds({int page = 1, int perPage = 5}) async {
    try {
      final response = await _apiServices.getAds(page, perPage);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<CouponResponse>> applyCoupon(int packageId, String coupon) async {
    try {
      final response = await _apiServices.applyCoupon(packageId, coupon);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<BuyPackageResponse>> buyPackage(BuyPackageRequest request) async {
    try {
      final response = await _apiServices.buyPackage(request);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }

  Future<ApiResult<BuyGiftResponse>> buyGift(BuyGiftRequest request) async {
    try {
      final response = await _apiServices.buyGift(request);
      return Success(response);
    } catch (error) {
      return Failure(ApiErrorHandler.handle(error));
    }
  }
}
