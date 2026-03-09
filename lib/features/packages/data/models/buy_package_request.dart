import 'package:json_annotation/json_annotation.dart';

part 'buy_package_request.g.dart';

@JsonSerializable()
class BuyPackageRequest {
  @JsonKey(name: 'package_id')
  final int packageId;
  @JsonKey(name: 'coupon')
  final String? couponCode;

  BuyPackageRequest({required this.packageId, this.couponCode});

  Map<String, dynamic> toJson() => _$BuyPackageRequestToJson(this);
}
