import 'package:json_annotation/json_annotation.dart';

part 'buy_package_response.g.dart';

@JsonSerializable()
class BuyPackageResponse {
  @JsonKey(name: 'payment_url')
  final String? paymentUrl;
  @JsonKey(name: 'order_id')
  final int? orderId;
  final BuyPackageData? data;

  BuyPackageResponse({this.paymentUrl, this.orderId, this.data});

  factory BuyPackageResponse.fromJson(Map<String, dynamic> json) => _$BuyPackageResponseFromJson(json);
}

@JsonSerializable()
class BuyPackageData {
  @JsonKey(name: 'tran_ref')
  final String? tranRef;
  @JsonKey(name: 'tran_type')
  final String? tranType;
  @JsonKey(name: 'cart_id')
  final String? cartId;
  @JsonKey(name: 'cart_description')
  final String? cartDescription;
  @JsonKey(name: 'cart_currency')
  final String? cartCurrency;
  @JsonKey(name: 'cart_amount')
  final String? cartAmount;
  @JsonKey(name: 'callback')
  final String? callback;
  @JsonKey(name: 'return')
  final String? returnUrl;
  @JsonKey(name: 'redirect_url')
  final String? redirectUrl;

  BuyPackageData({
    this.tranRef,
    this.tranType,
    this.cartId,
    this.cartDescription,
    this.cartCurrency,
    this.cartAmount,
    this.callback,
    this.returnUrl,
    this.redirectUrl,
  });

  factory BuyPackageData.fromJson(Map<String, dynamic> json) => _$BuyPackageDataFromJson(json);
}
