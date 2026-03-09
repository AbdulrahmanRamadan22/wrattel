// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'buy_package_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BuyPackageResponse _$BuyPackageResponseFromJson(Map<String, dynamic> json) =>
    BuyPackageResponse(
      paymentUrl: json['payment_url'] as String?,
      orderId: (json['order_id'] as num?)?.toInt(),
      data: json['data'] == null
          ? null
          : BuyPackageData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$BuyPackageResponseToJson(BuyPackageResponse instance) =>
    <String, dynamic>{
      'payment_url': instance.paymentUrl,
      'order_id': instance.orderId,
      'data': instance.data,
    };

BuyPackageData _$BuyPackageDataFromJson(Map<String, dynamic> json) =>
    BuyPackageData(
      tranRef: json['tran_ref'] as String?,
      tranType: json['tran_type'] as String?,
      cartId: json['cart_id'] as String?,
      cartDescription: json['cart_description'] as String?,
      cartCurrency: json['cart_currency'] as String?,
      cartAmount: json['cart_amount'] as String?,
      callback: json['callback'] as String?,
      returnUrl: json['return'] as String?,
      redirectUrl: json['redirect_url'] as String?,
    );

Map<String, dynamic> _$BuyPackageDataToJson(BuyPackageData instance) =>
    <String, dynamic>{
      'tran_ref': instance.tranRef,
      'tran_type': instance.tranType,
      'cart_id': instance.cartId,
      'cart_description': instance.cartDescription,
      'cart_currency': instance.cartCurrency,
      'cart_amount': instance.cartAmount,
      'callback': instance.callback,
      'return': instance.returnUrl,
      'redirect_url': instance.redirectUrl,
    };
