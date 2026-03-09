import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/core/networking/api_result.dart';
import 'package:wrattel/features/home/data/models/ads_response.dart';
import 'package:wrattel/features/packages/data/models/package_plan.dart';
import '../data/repos/packages_repo.dart';
import 'packages_state.dart';

class PackagesCubit extends Cubit<PackagesState> {
  final PackagesRepo _packagesRepo;

  PackagesCubit(this._packagesRepo) : super(const PackagesInitial());

  Future<void> getPackages() async {
    emit(const PackagesLoading());
    
    final results = await Future.wait([
      _packagesRepo.getPackages(),
      _packagesRepo.getAds(),
    ]);

    final packagesResult = results[0] as ApiResult<List<PackagePlan>>;
    final adsResult = results[1] as ApiResult<AdsResponse>;

    if (packagesResult is Success && adsResult is Success) {
      final packages = (packagesResult as Success).data;
      final adsResponse = (adsResult as Success).data;
      
      // Filter ads to only include those with coupons
      final filteredAds = adsResponse.data?.data?.where((ad) => ad.coupon != null).toList() ?? [];

      emit(PackagesSuccess(packages, ads: filteredAds));
    } else {
      if (packagesResult is Failure) {
        emit(PackagesError((packagesResult as Failure).error));
      } else if (adsResult is Failure) {
        emit(PackagesError((adsResult as Failure).error));
      }
    }
  }
}
