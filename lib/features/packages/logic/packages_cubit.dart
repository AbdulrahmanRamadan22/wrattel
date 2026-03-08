import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/features/home/data/models/ads_response.dart';
import 'package:wrattel/features/packages/data/models/package_plan.dart';
import '../data/repos/packages_repo.dart';
import 'packages_state.dart';
import '../../../../core/networking/api_error_handler.dart';

class PackagesCubit extends Cubit<PackagesState> {
  final PackagesRepo _packagesRepo;

  PackagesCubit(this._packagesRepo) : super(const PackagesInitial());

  Future<void> getPackages() async {
    emit(const PackagesLoading());
    try {
      final results = await Future.wait([
        _packagesRepo.getPackages(),
        _packagesRepo.getAds(),
      ]);

      final packages = results[0] as List<PackagePlan>;
      final adsResponse = results[1] as AdsResponse;
      
      // Filter ads to only include those with coupons
      final filteredAds = adsResponse.data?.data?.where((ad) => ad.coupon != null).toList() ?? [];

      emit(PackagesSuccess(packages, ads: filteredAds));
    } catch (e) {
      emit(PackagesError(ApiErrorHandler.handle(e)));
    }
  }
}
