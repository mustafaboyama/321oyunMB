import 'package:equatable/equatable.dart';

import '../adapters/purchase_adapter.dart';
import '../entities/purchase_record.dart';

/// The outcome of a purchase attempt, as the client should react to it —
/// deliberately does not expose a raw balance (spec: "Client tarafından
/// gönderilen bakiye değerine güvenme" — the inverse also holds: the
/// client is never handed a balance to trust either, it re-reads the
/// relevant resource provider after a successful purchase).
final class PurchaseOutcome extends Equatable {
  const PurchaseOutcome({
    required this.status,
    required this.productId,
    this.transactionId,
  });

  final PurchaseResultStatus status;
  final String productId;
  final String? transactionId;

  bool get isSuccess => status == PurchaseResultStatus.completed;

  @override
  List<Object?> get props => [status, productId, transactionId];
}

/// Scaffolded contract for purchasing a [StoreProduct]. The only
/// implementation is [MockPurchaseRepository] — the client only ever
/// requests an intent ("buy this productId"); this repository computes
/// and owns the resulting grant, exactly like every other economy
/// repository in this app (energy, tickets).
abstract interface class PurchaseRepository {
  /// Buys [productId] for [userId] via the injected [PurchaseAdapter]
  /// for [platform]. On [PurchaseResultStatus.completed], routes the
  /// grant to `energy_domain`/`tournament_domain`/this package's Gold
  /// repository based on the product's [ProductKind] — idempotent on the
  /// adapter-issued transaction id, so a replayed completion callback
  /// (a real store's purchase-update stream can redeliver the same
  /// transaction) never grants twice. Never grants anything for any
  /// other status.
  Future<PurchaseOutcome> purchaseProduct({
    required String userId,
    required String productId,
    required PurchasePlatform platform,
  });

  /// Re-applies any of [userId]'s previously-completed purchases that
  /// weren't fully granted (spec: restore infrastructure) — safe to call
  /// any time, idempotent for the same reason [purchaseProduct] is.
  Future<void> restorePurchases({required String userId});
}
