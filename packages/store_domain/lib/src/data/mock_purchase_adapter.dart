import '../domain/adapters/purchase_adapter.dart';
import '../domain/entities/purchase_record.dart';

/// DEVELOPMENT-ONLY [PurchaseAdapter]. Simulates a purchase that always
/// completes after [simulatedDelay]. Never wire this into a
/// staging/production build — a fabricated "always succeeds" purchase
/// must never ship (see [UnavailablePurchaseAdapter] for the safe
/// default until a real store SDK/provider is chosen, tracked in
/// `docs/unresolved-decisions.md`).
final class MockPurchaseAdapter implements PurchaseAdapter {
  const MockPurchaseAdapter({
    this.simulatedDelay = const Duration(milliseconds: 400),
  });

  final Duration simulatedDelay;

  @override
  Future<PurchaseAdapterResult> purchase({
    required String productId,
    required PurchasePlatform platform,
  }) async {
    await Future<void>.delayed(simulatedDelay);
    return PurchaseAdapterResult(
      status: PurchaseResultStatus.completed,
      transactionId:
          'mock-txn-$productId-${DateTime.now().microsecondsSinceEpoch}',
    );
  }

  @override
  Future<List<PurchaseRecord>> restorePurchases({
    required String userId,
  }) async => const [];
}
