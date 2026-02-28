import '../../../../core/networking/api_services.dart';
import '../models/package_plan.dart';

class PackagesRepo {
  final ApiServices _apiServices;

  const PackagesRepo(this._apiServices);

  Future<List<PackagePlan>> getPackages({int page = 1, int perPage = 10}) async {
    final response = await _apiServices.getPackages(page, perPage);
    return response.packages.data;
  }
}
