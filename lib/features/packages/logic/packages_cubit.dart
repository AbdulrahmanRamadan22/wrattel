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
    
    final result = await _packagesRepo.getPackages();

    switch (result) {
      case Success(data: final packages):
        emit(PackagesSuccess(packages));
      case Failure(error: final error):
        emit(PackagesError(error));
    }
  }
}
