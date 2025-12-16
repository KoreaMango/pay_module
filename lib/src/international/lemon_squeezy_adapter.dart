import 'dart:async';

import '../payment_adapter.dart';
import '../payment_models.dart';

/// Placeholder adapter showing how a Lemon Squeezy (or similar) integration
/// could plug into the payment interface. Replace internals with real SDK/API.
class LemonSqueezyAdapter implements PaymentAdapter {
  final StreamController<PaymentResult> _controller = StreamController.broadcast();
  bool _initialized = false;

  @override
  String get id => 'lemon_squeezy';

  @override
  Stream<PaymentResult> get purchaseUpdates => _controller.stream;

  @override
  Future<void> initialize() async {
    _initialized = true;
  }

  @override
  Future<List<PaymentProduct>> loadProducts(List<String> productIds) async {
    _checkInitialized();
    // Replace with Lemon Squeezy product retrieval if available.
    return productIds
        .map(
          (id) => PaymentProduct(
            id: id,
            title: id,
            description: 'Lemon Squeezy product $id',
            price: 0,
            currency: 'USD',
            consumable: false,
          ),
        )
        .toList();
  }

  @override
  Future<void> purchase(PaymentProduct product, {Map<String, Object?>? payload}) async {
    _checkInitialized();
    final transactionId = DateTime.now().millisecondsSinceEpoch.toString();
    _controller.add(
      PaymentResult(
        status: PaymentStatus.success,
        purchase: PaymentPurchase(
          productId: product.id,
          transactionId: transactionId,
          payload: payload,
        ),
      ),
    );
  }

  @override
  Future<void> restorePurchases() async {
    _checkInitialized();
    // Most web-based payment processors do not support restore semantics; no-op.
  }

  @override
  Future<void> dispose() async {
    await _controller.close();
  }

  void _checkInitialized() {
    if (!_initialized) {
      throw StateError('LemonSqueezyAdapter.initialize must be called first');
    }
  }
}
