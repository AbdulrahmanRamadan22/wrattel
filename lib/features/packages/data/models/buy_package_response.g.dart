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
      id: json['id'] as String?,
      tranRef: json['tran_ref'] as String?,
      tranType: json['tran_type'] as String?,
      cartId: json['cart_id'] as String?,
      cartDescription: json['cart_description'] as String?,
      cartCurrency: json['cart_currency'] as String?,
      currency: json['currency'] as String?,
      cartAmount: json['cart_amount'] as String?,
      amountTotal: json['amountTotal'] as num?,
      callback: json['callback'] as String?,
      returnUrl: json['return'] as String?,
      redirectUrl: json['redirect_url'] as String?,
      url: json['url'] as String?,
      customerDetails: json['customer_details'] == null
          ? null
          : CustomerDetails.fromJson(
              json['customer_details'] as Map<String, dynamic>,
            ),
      afterCompletion: json['afterCompletion'] as Map<String, dynamic>?,
    );

Map<String, dynamic> _$BuyPackageDataToJson(BuyPackageData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'tran_ref': instance.tranRef,
      'tran_type': instance.tranType,
      'cart_id': instance.cartId,
      'cart_description': instance.cartDescription,
      'cart_currency': instance.cartCurrency,
      'currency': instance.currency,
      'cart_amount': instance.cartAmount,
      'amountTotal': instance.amountTotal,
      'callback': instance.callback,
      'return': instance.returnUrl,
      'redirect_url': instance.redirectUrl,
      'url': instance.url,
      'customer_details': instance.customerDetails?.toJson(),
      'afterCompletion': instance.afterCompletion,
    };

CustomerDetails _$CustomerDetailsFromJson(Map<String, dynamic> json) =>
    CustomerDetails(
      name: json['name'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      street1: json['street1'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      country: json['country'] as String?,
      ip: json['ip'] as String?,
    );

Map<String, dynamic> _$CustomerDetailsToJson(CustomerDetails instance) =>
    <String, dynamic>{
      'name': instance.name,
      'email': instance.email,
      'phone': instance.phone,
      'street1': instance.street1,
      'city': instance.city,
      'state': instance.state,
      'country': instance.country,
      'ip': instance.ip,
    };
