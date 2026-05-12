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
    final status = json['status'];
    // الـ status ممكن يكون bool أو String
    final bool success = status == true ||
        status == 'true' ||
        status == 1 ||
        status == '1';
    return PaymentResultModel(
      isSuccess: success,
      message: json['message']?.toString() ??
          (success ? 'تمت عملية الدفع بنجاح' : 'فشلت عملية الدفع'),
      receivedStatus: json['received_status']?.toString(),
    );
  }
}
