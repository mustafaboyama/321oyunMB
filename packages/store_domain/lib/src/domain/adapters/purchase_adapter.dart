import 'package:equatable/equatable.dart';

import '../entities/purchase_record.dart';

/// Only [completed] should ever cause a caller to grant a product —
/// [cancelled]/[failed] must never grant anything, and [notAvailable]
/// means no real store is connected (e.g. [UnavailablePurchaseAdapter]
/// in a non-development build) and must never be treated as a fake
/// success (spec: "Gerçek provider bağlı değilse production ortamında
/// sahte başarılı satın alma oluşturma").
enum PurchaseResultStatus { completed, cancelled, failed, notAvailable }

final class PurchaseAdapterResult extends Equatable {
  const PurchaseAdapterResult({required this.status, this.transactionId});

  final PurchaseResultStatus status;

  /// The store-issued transaction id — always present when [status] is
  /// [PurchaseResultStatus.completed], `null` otherwise.
  final String? transactionId;

  bool get isCompleted => status == PurchaseResultStatus.completed;

  @override
  List<Object?> get props => [status, transactionId];
}

/// Provider-agnostic purchase sink, mirroring `RewardedAdAdapter`'s role
/// for ads. No implementation here ever talks to a real store — see
/// [MockPurchaseAdapter] (development-only) and
/// [UnavailablePurchaseAdapter] (the safe default everywhere else). A
/// production adapter (StoreKit, Google Play Billing, a web payment
/// provider) implements this same interface in the consuming app, one
/// per [PurchasePlatform], never in a domain package.
abstract interface class PurchaseAdapter {
  Future<PurchaseAdapterResult> purchase({
    required String productId,
    required PurchasePlatform platform,
  });

  /// Re-delivers previously-completed purchases (spec: "Satın alma geri
  /// yükleme/restore altyapısını hazırla") — every current
  /// implementation returns an empty list; a real store SDK would query
  /// its own purchase history here.
  Future<List<PurchaseRecord>> restorePurchases({required String userId});
}
