import 'dart:async';

import 'payment_adapter.dart';
import 'payment_models.dart';

class PaymentPlugin {
  PaymentPlugin(this._adapter) {
    _subscription = _adapter.purchaseUpdates.listen(_controller.add);
  }

  PaymentAdapter _adapter;
  late StreamSubscription<PaymentResult> _subscription;
  final StreamController<PaymentResult> _controller = StreamController.broadcast();

  PaymentAdapter get adapter => _adapter;

  Stream<PaymentResult> get purchaseUpdates => _controller.stream;

  Future<void> initialize() => _adapter.initialize();

  Future<List<PaymentProduct>> loadProducts(List<String> productIds) => _adapter.loadProducts(productIds);

  Future<void> purchase(PaymentProduct product, {Map<String, Object?>? payload}) =>
      _adapter.purchase(product, payload: payload);

  Future<void> restorePurchases() => _adapter.restorePurchases();

  Future<void> swapAdapter(PaymentAdapter adapter) async {
    await _subscription.cancel();
    await _adapter.dispose();
    _adapter = adapter;
    await _adapter.initialize();
    _subscription = _adapter.purchaseUpdates.listen(_controller.add);
  }

  Future<void> dispose() async {
    await _subscription.cancel();
    await _adapter.dispose();
    await _controller.close();
  }
}
