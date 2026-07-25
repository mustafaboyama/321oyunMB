import 'package:equatable/equatable.dart';

/// Which store processed a purchase — kept separable per spec ("App
/// Store ürünleri, Google Play ürünleri, Web ödeme sağlayıcısı
/// birbirinden ayrılabilsin") even though every current
/// [PurchaseAdapter] implementation is a platform-agnostic mock; a real
/// integration would pick the adapter (and therefore this value) from
/// the running platform at the composition root.
enum PurchasePlatform { appStore, googlePlay, web }

/// One completed purchase, keyed by the store-issued [transactionId] —
/// this is the row [MockPurchaseRepository] scans before granting
/// anything, so the same transaction can never grant twice (spec: "Aynı
/// transactionId iki kez ürün vermesin").
final class PurchaseRecord extends Equatable {
  const PurchaseRecord({
    required this.transactionId,
    required this.userId,
    required this.productId,
    required this.platform,
    required this.occurredAt,
  });

  final String transactionId;
  final String userId;
  final String productId;
  final PurchasePlatform platform;
  final DateTime occurredAt;

  @override
  List<Object?> get props => [
    transactionId,
    userId,
    productId,
    platform,
    occurredAt,
  ];
}
