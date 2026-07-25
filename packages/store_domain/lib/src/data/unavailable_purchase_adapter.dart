import '../domain/adapters/purchase_adapter.dart';
import '../domain/entities/purchase_record.dart';

/// Safe default [PurchaseAdapter] for every build until a real store
/// SDK/provider is chosen (see `docs/unresolved-decisions.md`) — always
/// reports [PurchaseResultStatus.notAvailable] rather than fabricating a
/// successful purchase. Mirrors [UnavailableRewardedAdAdapter]'s role: a
/// caller must treat "not available" the same as "not purchased," never
/// attempt to charge the user, and never grant anything.
final class UnavailablePurchaseAdapter implements PurchaseAdapter {
  const UnavailablePurchaseAdapter();

  @override
  Future<PurchaseAdapterResult> purchase({
    required String productId,
    required PurchasePlatform platform,
  }) async =>
      const PurchaseAdapterResult(status: PurchaseResultStatus.notAvailable);

  @override
  Future<List<PurchaseRecord>> restorePurchases({
    required String userId,
  }) async => const [];
}
