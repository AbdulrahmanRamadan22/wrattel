class BuyGiftResponse {
  final bool? status;
  final String? paymentUrl;
  final int? orderId;

  BuyGiftResponse({this.status, this.paymentUrl, this.orderId});

  factory BuyGiftResponse.fromJson(Map<String, dynamic> json) {
    return BuyGiftResponse(
      status: json['status'] as bool?,
      paymentUrl: json['payment_url'] as String?,
      orderId: json['order_id'] as int?,
    );
  }
}
