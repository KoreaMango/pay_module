import 'dart:async';

import '../payment_adapter.dart';
import '../payment_models.dart';

/// Basic example adapter to demonstrate how a third-party gateway like PayPal
/// could slot into the same interface. Replace the internals with the actual
/// PayPal SDK calls required by your app.
class PayPalAdapter implements PaymentAdapter {
  final StreamController<PaymentResult> _controller = StreamController.broadcast();
  bool _initialized = false;

  @override
  String get id => 'paypal';

  @override
  Stream<PaymentResult> get purchaseUpdates => _controller.stream;

  @override
  Future<void> initialize() async {
    _initialized = true;
  }

  @override
  Future<List<PaymentProduct>> loadProducts(List<String> productIds) async {
    _checkInitialized();
    // Replace with a real product lookup against PayPal if needed.
    return productIds
        .map(
          (id) => PaymentProduct(
            id: id,
            title: id,
            description: 'PayPal product $id',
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
    // Simulate a payment flow; replace with real PayPal SDK.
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
    // Most web/payments providers do not have restore behavior; no-op by default.
  }

  @override
  Future<void> dispose() async {
    await _controller.close();
  }

  void _checkInitialized() {
    if (!_initialized) {
      throw StateError('PayPalAdapter.initialize must be called first');
    }
  }
}
