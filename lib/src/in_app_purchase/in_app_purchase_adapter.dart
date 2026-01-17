import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';

import '../payment_adapter.dart';
import '../payment_models.dart';

class InAppPurchaseAdapter implements PaymentAdapter {
  InAppPurchaseAdapter({InAppPurchase? instance}) : _iap = instance ?? InAppPurchase.instance;

  final InAppPurchase _iap;
  final StreamController<PaymentResult> _controller = StreamController.broadcast();
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  final Map<String, PaymentPurchase> _ownedPurchases = <String, PaymentPurchase>{};
  bool _initialized = false;

  @override
  String get id => 'in_app_purchase';

  @override
  Stream<PaymentResult> get purchaseUpdates => _controller.stream;

  @override
  Future<void> initialize() async {
    final available = await _iap.isAvailable();
    if (!available) {
      throw StateError('Store not available on this device');
    }

    _subscription = _iap.purchaseStream.listen(
      _handlePurchases,
      onError: (Object error, StackTrace stack) {
        _controller.add(
          PaymentResult(
            status: PaymentStatus.failure,
            errorMessage: error.toString(),
          ),
        );
      },
    );

    _initialized = true;
  }

  @override
  Future<List<PaymentProduct>> loadProducts(List<String> productIds) async {
    _checkInitialized();
    final response = await _iap.queryProductDetails(productIds.toSet());
    if (response.error != null) {
      throw StateError(response.error!.message);
    }
    return response.productDetails
        .map(
          (p) => PaymentProduct(
            id: p.id,
            title: p.title,
            description: p.description,
            price: p.rawPrice,
            currency: p.currencyCode,
            // The in_app_purchase API does not expose consumable metadata directly.
            // Default to true; override by constructing PaymentProduct manually if needed.
            consumable: true,
          ),
        )
        .toList();
  }

  @override
  Future<void> purchase(PaymentProduct product, {Map<String, Object?>? payload}) async {
    _checkInitialized();

    if (!product.consumable) {
      final existingPurchase = _ownedPurchases[product.id];
      if (existingPurchase != null) {
        _controller.add(
          PaymentResult(
            status: PaymentStatus.restored,
            purchase: existingPurchase,
          ),
        );
        return;
      }
    }

    final detailsResponse = await _iap.queryProductDetails({product.id});
    if (detailsResponse.productDetails.isEmpty) {
      throw StateError('Product ${product.id} not found');
    }

    final productDetails = detailsResponse.productDetails.first;
    final param = PurchaseParam(productDetails: productDetails, applicationUserName: payload?['user'] as String?);

    if (product.consumable) {
      await _iap.buyConsumable(purchaseParam: param, autoConsume: true);
    } else {
      await _iap.buyNonConsumable(purchaseParam: param);
    }
  }

  @override
  Future<void> restorePurchases() async {
    _checkInitialized();
    await _iap.restorePurchases();
  }

  @override
  Future<void> dispose() async {
    await _subscription?.cancel();
    await _controller.close();
  }

  void _handlePurchases(List<PurchaseDetails> purchases) {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          _controller.add(PaymentResult(status: PaymentStatus.pending));
          break;
        case PurchaseStatus.canceled:
          _controller.add(PaymentResult(status: PaymentStatus.canceled));
          break;
        case PurchaseStatus.purchased:
          final paymentPurchase = _cacheOwnedPurchase(purchase);
          _controller.add(
            PaymentResult(
              status: PaymentStatus.success,
              purchase: paymentPurchase,
            ),
          );
          _completeIfNeeded(purchase);
          break;
        case PurchaseStatus.error:
          _controller.add(
            PaymentResult(
              status: PaymentStatus.failure,
              errorMessage: purchase.error?.message,
            ),
          );
          break;
        case PurchaseStatus.restored:
          final paymentPurchase = _cacheOwnedPurchase(purchase);
          _controller.add(
            PaymentResult(
              status: PaymentStatus.restored,
              purchase: paymentPurchase,
            ),
          );
          _completeIfNeeded(purchase);
          break;
      }
    }
  }

  void _completeIfNeeded(PurchaseDetails purchase) {
    if (purchase.pendingCompletePurchase) {
      _iap.completePurchase(purchase);
    }
  }

  PaymentPurchase _cacheOwnedPurchase(PurchaseDetails purchase) {
    final paymentPurchase = PaymentPurchase(
      productId: purchase.productID,
      transactionId: purchase.purchaseID ?? '',
      payload: <String, Object?>{
        'verificationData': purchase.verificationData.serverVerificationData,
        'localVerificationData': purchase.verificationData.localVerificationData,
      },
    );
    _ownedPurchases[purchase.productID] = paymentPurchase;
    return paymentPurchase;
  }

  void _checkInitialized() {
    if (!_initialized) {
      throw StateError('InAppPurchaseAdapter.initialize must be called first');
    }
  }
}
