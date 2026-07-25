import 'package:equatable/equatable.dart';

import 'store_product.dart';

/// Every price/amount lives here — never hardcoded in a widget — so the
/// number the Market screen displays can never drift from what
/// [MockPurchaseRepository] actually grants. Bigger packs are
/// deliberately priced cheaper per unit (energy: 9,99/4 ≈ 2,50 → 19,99/10
/// ≈ 2,00 → 34,99/20 ≈ 1,75; tickets: 9,99/1 = 9,99 → 39,99/5 ≈ 8,00 →
/// 69,99/10 ≈ 7,00), matching the product spec's "büyük paket birim
/// başına daha avantajlı olsun."
final class ProductCatalogConfig extends Equatable {
  const ProductCatalogConfig({this.products = _defaultProducts});

  final List<StoreProduct> products;

  StoreProduct? productById(String productId) {
    for (final product in products) {
      if (product.productId == productId) return product;
    }
    return null;
  }

  List<StoreProduct> productsOfKind(ProductKind kind) =>
      products.where((p) => p.kind == kind).toList();

  @override
  List<Object?> get props => [products];
}

const List<StoreProduct> _defaultProducts = [
  StoreProduct(
    productId: 'energy_4',
    kind: ProductKind.energy,
    amount: 4,
    displayPrice: '₺9,99',
  ),
  StoreProduct(
    productId: 'energy_10',
    kind: ProductKind.energy,
    amount: 10,
    displayPrice: '₺19,99',
  ),
  StoreProduct(
    productId: 'energy_20',
    kind: ProductKind.energy,
    amount: 20,
    displayPrice: '₺34,99',
  ),
  StoreProduct(
    productId: 'tickets_1',
    kind: ProductKind.ticket,
    amount: 1,
    displayPrice: '₺9,99',
  ),
  StoreProduct(
    productId: 'tickets_5',
    kind: ProductKind.ticket,
    amount: 5,
    displayPrice: '₺39,99',
  ),
  StoreProduct(
    productId: 'tickets_10',
    kind: ProductKind.ticket,
    amount: 10,
    displayPrice: '₺69,99',
  ),
  StoreProduct(
    productId: 'gold_monthly',
    kind: ProductKind.goldMembership,
    amount: 0,
    displayPrice: '₺99,99',
    durationDays: 30,
  ),
];
