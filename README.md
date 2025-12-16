# pay_module

플러터에서 결제 게이트웨이를 어댑터/플러그인 패턴으로 갈아끼울 수 있게 하는 모듈입니다. `in_app_purchase` 기반 IAP(iOS/Android), PayPal, Lemon Squeezy 등과 같은 해외 결제 어댑터를 동일한 인터페이스로 다룹니다.

## 구조

- `PaymentAdapter`: 결제 게이트웨이가 구현해야 하는 공통 인터페이스.
- `PaymentPlugin`: 활성 어댑터를 관리하고 `purchaseUpdates` 스트림을 포워딩하며, 런타임에 어댑터를 교체(swap) 가능.
- `PaymentResult/PaymentProduct/PaymentPurchase`: 결제 결과와 상품 정보를 표현하는 공통 모델.
- 어댑터 예시
  - `src/in_app_purchase/in_app_purchase_adapter.dart`: in_app_purchase 기반 IAP.
  - `src/international/paypal_adapter.dart`: PayPal 스텁.
  - `src/international/lemon_squeezy_adapter.dart`: Lemon Squeezy 스텁.

## 기본 사용 예시

```dart
final plugin = PaymentPlugin(InAppPurchaseAdapter());
await plugin.initialize();

final products = await plugin.loadProducts(['product_a']);

plugin.purchaseUpdates.listen((result) {
  // success/pending/failure/restored 등 처리
});

await plugin.purchase(products.first, payload: {'user': 'user-id'});

// 해외 결제로 변경
await plugin.swapAdapter(PayPalAdapter());
await plugin.purchase(products.first);
```

## 서버 검증 권장 흐름

- 클라이언트 모듈 안에서 “서버 검증”을 직접 처리하지 마세요. 클라이언트는 영수증/토큰을 수집해 서버로 전달하는 역할만 합니다.
- IAP의 경우 `PaymentResult.purchase.payload`에 `verificationData`/`localVerificationData`가 담겨 있으니 이를 **서버로 전송**하고, 서버가 스토어(앱스토어/플레이스토어)와 통신해 검증을 수행하도록 하세요.
- PayPal, Lemon Squeezy 같은 해외 결제도 동일하게, SDK가 반환한 토큰/세션/트랜잭션 ID를 서버로 보내고, 서버 SDK나 웹훅을 통해 최종 상태를 확정하세요.
- 클라이언트는 서버 응답 또는 푸시/폴링을 통해 최종 성공/실패 상태를 반영하고, 검증 중에는 UI를 “처리 중” 상태로 두는 것이 안전합니다.
- 모듈 레벨에서 할 수 있는 일은 검증 대상 필드를 `payload`로 노출하는 것뿐입니다. 실제 검증 로직은 백엔드에 두는 것이 보안상 안전합니다.

## 테스트

```
flutter test
```

## 라이선스

MIT
