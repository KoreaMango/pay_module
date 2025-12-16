import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pay_module/pay_module.dart';

void main() {
  group('PaymentPlugin', () {
    test('forwards updates and can swap adapters', () async {
      final first = _FakeAdapter('first');
      final plugin = PaymentPlugin(first);
      await plugin.initialize();

      final results = <PaymentResult>[];
      final sub = plugin.purchaseUpdates.listen(results.add);

      final product = PaymentProduct(
        id: 'product_a',
        title: 'A',
        description: 'desc',
        price: 1,
        currency: 'USD',
      );

      await plugin.purchase(product, payload: {'origin': 'first'});

      final second = _FakeAdapter('second');
      await plugin.swapAdapter(second);
      await plugin.purchase(product, payload: {'origin': 'second'});

      await Future<void>.delayed(const Duration(milliseconds: 10));
      await plugin.dispose();
      await sub.cancel();

      expect(results.length, 2);
      expect(results.first.purchase?.payload?['adapter'], 'first');
      expect(results.last.purchase?.payload?['adapter'], 'second');
    });
  });
}

class _FakeAdapter implements PaymentAdapter {
  _FakeAdapter(this.id);

  @override
  final String id;

  final StreamController<PaymentResult> _controller = StreamController.broadcast();
  bool _initialized = false;

  @override
  Stream<PaymentResult> get purchaseUpdates => _controller.stream;

  @override
  Future<void> dispose() async {
    await _controller.close();
  }

  @override
  Future<void> initialize() async {
    _initialized = true;
  }

  @override
  Future<List<PaymentProduct>> loadProducts(List<String> productIds) async {
    _assertInit();
    return productIds
        .map(
          (id) => PaymentProduct(
            id: id,
            title: id,
            description: '',
            price: 0,
            currency: 'USD',
          ),
        )
        .toList();
  }

  @override
  Future<void> purchase(PaymentProduct product, {Map<String, Object?>? payload}) async {
    _assertInit();
    _controller.add(
      PaymentResult(
        status: PaymentStatus.success,
        purchase: PaymentPurchase(
          productId: product.id,
          transactionId: id,
          payload: <String, Object?>{
            'adapter': id,
            if (payload != null) ...payload,
          },
        ),
      ),
    );
  }

  @override
  Future<void> restorePurchases() async {
    _assertInit();
  }

  void _assertInit() {
    if (!_initialized) {
      throw StateError('Adapter $id not initialized');
    }
  }
}
