import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/repos/packages_repo.dart';
import 'packages_state.dart';
import '../../../../core/networking/api_error_handler.dart';

class PackagesCubit extends Cubit<PackagesState> {
  final PackagesRepo _packagesRepo;

  PackagesCubit(this._packagesRepo) : super(const PackagesInitial());

  Future<void> getPackages() async {
    emit(const PackagesLoading());
    try {
      final packages = await _packagesRepo.getPackages();
      emit(PackagesSuccess(packages));
    } catch (e) {
      emit(PackagesError(ApiErrorHandler.handle(e)));
    }
  }
}
