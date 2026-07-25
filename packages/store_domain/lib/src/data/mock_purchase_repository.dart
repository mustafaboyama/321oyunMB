// ignore_for_file: prefer_initializing_formals
// Every constructor param here is intentionally public (e.g. `store`)
// while its backing field is private (`_store`) — an initializing
// formal can't do that rename, so the lint's suggestion doesn't apply.
import 'dart:convert';

import 'package:energy_domain/energy_domain.dart';
import 'package:shared_models/shared_models.dart';
import 'package:tournament_domain/tournament_domain.dart';

import '../domain/adapters/purchase_adapter.dart';
import '../domain/entities/product_catalog_config.dart';
import '../domain/entities/purchase_record.dart';
import '../domain/entities/store_product.dart';
import '../domain/repositories/gold_membership_repository.dart';
import '../domain/repositories/purchase_repository.dart';

/// DEVELOPMENT-ONLY [PurchaseRepository]. Orchestrates across
/// `energy_domain`, `tournament_domain`, and this package's
/// [GoldMembershipRepository] — the one place in the app allowed to
/// grant into all three from a single purchase, so none of those
/// packages need to know purchases exist. No real store integration, no
/// receipt verification beyond what [PurchaseAdapter] itself does.
final class MockPurchaseRepository implements PurchaseRepository {
  MockPurchaseRepository({
    required KeyValueStore store,
    required PurchaseAdapter adapter,
    required ProductCatalogConfig catalog,
    required EnergyRepository energyRepository,
    required TournamentRepository tournamentRepository,
    required GoldMembershipRepository goldMembershipRepository,
    required EnergyEconomyConfig energyEconomyConfig,
  }) : _store = store,
       _adapter = adapter,
       _catalog = catalog,
       _energyRepository = energyRepository,
       _tournamentRepository = tournamentRepository,
       _goldMembershipRepository = goldMembershipRepository,
       _energyEconomyConfig = energyEconomyConfig;

  static const _recordsKey = 'store_domain.purchase_records';

  final KeyValueStore _store;
  final PurchaseAdapter _adapter;
  final ProductCatalogConfig _catalog;
  final EnergyRepository _energyRepository;
  final TournamentRepository _tournamentRepository;
  final GoldMembershipRepository _goldMembershipRepository;
  final EnergyEconomyConfig _energyEconomyConfig;

  @override
  Future<PurchaseOutcome> purchaseProduct({
    required String userId,
    required String productId,
    required PurchasePlatform platform,
  }) async {
    final product = _catalog.productById(productId);
    if (product == null) {
      throw ArgumentError.value(productId, 'productId', 'Unknown product');
    }

    final result = await _adapter.purchase(
      productId: productId,
      platform: platform,
    );
    if (!result.isCompleted) {
      return PurchaseOutcome(
        status: result.status,
        productId: productId,
        transactionId: result.transactionId,
      );
    }

    final transactionId = result.transactionId!;
    await _grantIfNeeded(
      userId: userId,
      product: product,
      transactionId: transactionId,
      platform: platform,
    );
    return PurchaseOutcome(
      status: PurchaseResultStatus.completed,
      productId: productId,
      transactionId: transactionId,
    );
  }

  @override
  Future<void> restorePurchases({required String userId}) async {
    final records = await _adapter.restorePurchases(userId: userId);
    for (final record in records) {
      final product = _catalog.productById(record.productId);
      if (product == null) continue;
      await _grantIfNeeded(
        userId: userId,
        product: product,
        transactionId: record.transactionId,
        platform: record.platform,
      );
    }
  }

  /// Idempotent on [transactionId] — scanned against this repository's
  /// own [PurchaseRecord] ledger *before* granting, so a redelivered
  /// purchase-update callback (common with real store SDKs) or a
  /// `restorePurchases` re-listing an already-processed transaction
  /// never grants a second time. `energy_domain`/`tournament_domain`
  /// independently enforce the same guarantee on their own ledgers, so
  /// this is defense in depth, not the only line of protection.
  Future<void> _grantIfNeeded({
    required String userId,
    required StoreProduct product,
    required String transactionId,
    required PurchasePlatform platform,
  }) async {
    final records = await _readRecords();
    final userRecords = records[userId] ?? const [];
    if (userRecords.any((r) => r.transactionId == transactionId)) return;

    switch (product.kind) {
      case ProductKind.energy:
        await _energyRepository.grantEnergy(
          userId: userId,
          amount: product.amount,
          reason: EnergyTransactionReason.purchased,
          requestId: transactionId,
        );
      case ProductKind.ticket:
        await _tournamentRepository.grantPurchasedTickets(
          userId: userId,
          amount: product.amount,
          requestId: transactionId,
        );
      case ProductKind.goldMembership:
        final days = product.durationDays ?? 30;
        await _goldMembershipRepository.activateGold(
          userId: userId,
          expiresAt: DateTime.now().add(Duration(days: days)),
          requestId: transactionId,
        );
        await _energyRepository.setMaxEnergy(
          userId: userId,
          maxEnergy: _energyEconomyConfig.goldMaxEnergy,
        );
    }

    final record = PurchaseRecord(
      transactionId: transactionId,
      userId: userId,
      productId: product.productId,
      platform: platform,
      occurredAt: DateTime.now(),
    );
    records[userId] = [...userRecords, record];
    await _writeRecords(records);
  }

  Future<Map<String, List<PurchaseRecord>>> _readRecords() async {
    final raw = await _store.read(_recordsKey);
    if (raw == null || raw.isEmpty) return {};
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return json.map(
      (userId, value) => MapEntry(
        userId,
        (value as List<dynamic>)
            .map((e) => _recordFromJson(e as Map<String, dynamic>))
            .toList(),
      ),
    );
  }

  Future<void> _writeRecords(Map<String, List<PurchaseRecord>> records) {
    final json = records.map(
      (userId, list) => MapEntry(userId, list.map(_recordToJson).toList()),
    );
    return _store.write(_recordsKey, jsonEncode(json));
  }

  Map<String, dynamic> _recordToJson(PurchaseRecord r) => {
    'transactionId': r.transactionId,
    'userId': r.userId,
    'productId': r.productId,
    'platform': r.platform.name,
    'occurredAt': r.occurredAt.toIso8601String(),
  };

  PurchaseRecord _recordFromJson(Map<String, dynamic> json) => PurchaseRecord(
    transactionId: json['transactionId'] as String,
    userId: json['userId'] as String,
    productId: json['productId'] as String,
    platform: PurchasePlatform.values.byName(json['platform'] as String),
    occurredAt: DateTime.parse(json['occurredAt'] as String),
  );
}
