import 'package:flutter/foundation.dart';
import '../../home/data/models/ads_response.dart';
import '../data/models/package_plan.dart';
import '../../../../core/networking/api_error_model.dart';

@immutable
sealed class PackagesState {
  const PackagesState();
}

final class PackagesInitial extends PackagesState {
  const PackagesInitial();
}

final class PackagesLoading extends PackagesState {
  const PackagesLoading();
}

final class PackagesSuccess extends PackagesState {
  final List<PackagePlan> packages;
  final List<AdModel> ads;
  const PackagesSuccess(this.packages, {this.ads = const []});
}

final class PackagesError extends PackagesState {
  final ApiErrorModel error;
  const PackagesError(this.error);
}
