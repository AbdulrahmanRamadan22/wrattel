class BuyGiftRequest {
  final int packageId;
  final String recipientName;
  final String occasion;
  final String? message;

  BuyGiftRequest({
    required this.packageId,
    required this.recipientName,
    required this.occasion,
    this.message,
  });

  Map<String, dynamic> toJson() {
    return {
      'package_id': packageId,
      'recipient_name': recipientName,
      'occasion': occasion,
      if (message != null && message!.isNotEmpty) 'message': message,
    };
  }
}
