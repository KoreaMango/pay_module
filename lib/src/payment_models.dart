enum PaymentStatus {
  success,
  pending,
  failure,
  canceled,
  restored,
}

class PaymentProduct {
  PaymentProduct({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.currency,
    this.consumable = true,
  });

  final String id;
  final String title;
  final String description;
  final double price;
  final String currency;
  final bool consumable;
}

class PaymentPurchase {
  PaymentPurchase({
    required this.productId,
    required this.transactionId,
    this.payload,
  });

  final String productId;
  final String transactionId;
  final Map<String, Object?>? payload;
}

class PaymentResult {
  PaymentResult({
    required this.status,
    this.purchase,
    this.errorMessage,
  });

  final PaymentStatus status;
  final PaymentPurchase? purchase;
  final String? errorMessage;

  bool get isSuccess => status == PaymentStatus.success || status == PaymentStatus.restored;
}
