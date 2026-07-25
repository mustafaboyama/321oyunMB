import 'package:equatable/equatable.dart';

/// Which resource a [StoreProduct] grants — routes a completed purchase
/// to the right repository (`energy_domain`, `tournament_domain`, or
/// this package's own [GoldMembershipRepository]) without any of those
/// packages needing to know about purchases themselves.
enum ProductKind { energy, ticket, goldMembership }

/// One purchasable SKU. [displayPrice] is a plain formatted string
/// (e.g. `'₺19,99'`) rather than a currency/minor-units pair — this is a
/// development placeholder price; a real store integration would fetch
/// a locale-formatted price string per-platform instead (see
/// `docs/unresolved-decisions.md`'s "Payment provider" entry). A
/// completed purchase routes to `energy_domain`/`tournament_domain`/this
/// package's Gold repository based on [kind], without any of those
/// packages needing to know about purchases themselves.
final class StoreProduct extends Equatable {
  const StoreProduct({
    required this.productId,
    required this.kind,
    required this.amount,
    required this.displayPrice,
    this.durationDays,
  });

  final String productId;
  final ProductKind kind;

  /// Energy/ticket count granted; `0` for [ProductKind.goldMembership]
  /// (its effect is capacity + perks, not a resource amount).
  final int amount;
  final String displayPrice;

  /// Membership length in days — only set for [ProductKind.goldMembership].
  final int? durationDays;

  @override
  List<Object?> get props => [
    productId,
    kind,
    amount,
    displayPrice,
    durationDays,
  ];
}
