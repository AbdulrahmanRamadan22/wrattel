/// Model للرسبونس الذي يرجع من return URL بعد عملية الدفع
class PaymentResultModel {
  final bool isSuccess;
  final String message;
  final String? receivedStatus;

  const PaymentResultModel({
    required this.isSuccess,
    required this.message,
    this.receivedStatus,
  });

  factory PaymentResultModel.fromJson(Map<String, dynamic> json) {
    final dynamic rawStatus =
        json['status'] ?? json['success'] ?? json['isSuccess'] ?? json['payment_status'];
    // الـ status ممكن يكون bool أو String أو int
    final bool success = rawStatus == true ||
        rawStatus == 'true' ||
        rawStatus == 'success' ||
        rawStatus == 'paid' ||
        rawStatus == 'approved' ||
        rawStatus == 1 ||
        rawStatus == '1';
    return PaymentResultModel(
      isSuccess: success,
      message: json['message']?.toString() ??
          (success ? 'تمت عملية الدفع بنجاح' : 'فشلت عملية الدفع'),
      receivedStatus: json['received_status']?.toString() ?? rawStatus?.toString(),
    );
  }
}
