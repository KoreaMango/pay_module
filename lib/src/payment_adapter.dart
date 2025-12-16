import 'dart:async';

import 'payment_models.dart';

abstract class PaymentAdapter {
  String get id;

  Future<void> initialize();

  Future<List<PaymentProduct>> loadProducts(List<String> productIds);

  Future<void> restorePurchases();

  Future<void> dispose();

  Future<void> purchase(PaymentProduct product, {Map<String, Object?>? payload});

  Stream<PaymentResult> get purchaseUpdates;
}
