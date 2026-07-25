import 'package:energy_domain/energy_domain.dart';
import 'package:shared_models/shared_models.dart';
import 'package:store_domain/store_domain.dart';
import 'package:test/test.dart';
import 'package:tournament_domain/tournament_domain.dart';

void main() {
  late KeyValueStore store;
  late EnergyRepository energyRepository;
  late TournamentRepository tournamentRepository;
  late GoldMembershipRepository goldMembershipRepository;
  const catalog = ProductCatalogConfig();
  const energyConfig = EnergyEconomyConfig();

  MockPurchaseRepository buildRepository({required PurchaseAdapter adapter}) {
    store = InMemoryKeyValueStore();
    energyRepository = MockEnergyRepository(store: store, config: energyConfig);
    tournamentRepository = MockTournamentRepository(store: store);
    goldMembershipRepository = MockGoldMembershipRepository(store: store);
    return MockPurchaseRepository(
      store: store,
      adapter: adapter,
      catalog: catalog,
      energyRepository: energyRepository,
      tournamentRepository: tournamentRepository,
      goldMembershipRepository: goldMembershipRepository,
      energyEconomyConfig: energyConfig,
    );
  }

  group('purchaseProduct — energy', () {
    test('grants the configured amount on a completed purchase', () async {
      final repository = buildRepository(adapter: const MockPurchaseAdapter());
      // Spend down first so the fresh 20/20 seed has headroom — otherwise
      // the +10 grant would be silently capped to 0 and prove nothing.
      await energyRepository.spendEnergy(
        userId: 'u1',
        amount: 10,
        requestId: 'spend-1',
      );

      final outcome = await repository.purchaseProduct(
        userId: 'u1',
        productId: 'energy_10',
        platform: PurchasePlatform.googlePlay,
      );

      expect(outcome.isSuccess, isTrue);
      final state = await energyRepository.getEnergyState('u1');
      expect(state.currentEnergy, 20);
    });

    test('never grants for a notAvailable adapter result', () async {
      final repository = buildRepository(
        adapter: const UnavailablePurchaseAdapter(),
      );

      final outcome = await repository.purchaseProduct(
        userId: 'u1',
        productId: 'energy_10',
        platform: PurchasePlatform.web,
      );

      expect(outcome.isSuccess, isFalse);
      final state = await energyRepository.getEnergyState('u1');
      expect(
        state.currentEnergy,
        20,
        reason: 'unchanged from the seed — nothing granted',
      );
    });
  });

  group('purchaseProduct — tickets', () {
    test('credits the persistent pool, not the daily-free pool', () async {
      final repository = buildRepository(adapter: const MockPurchaseAdapter());

      await repository.purchaseProduct(
        userId: 'u1',
        productId: 'tickets_5',
        platform: PurchasePlatform.appStore,
      );

      final summary = await tournamentRepository.getTicketSummary('u1');
      expect(summary.persistentTickets, 5);
      expect(summary.dailyFreeTickets, 0);
    });
  });

  group('purchaseProduct — gold membership', () {
    test('activates Gold and raises the energy cap to the configured '
        'Gold max, never granting a free top-up to that amount', () async {
      final repository = buildRepository(adapter: const MockPurchaseAdapter());

      await repository.purchaseProduct(
        userId: 'u1',
        productId: 'gold_monthly',
        platform: PurchasePlatform.appStore,
      );

      final status = await goldMembershipRepository.getStatus('u1');
      expect(status.isActive, isTrue);

      final state = await energyRepository.getEnergyState('u1');
      expect(state.maxEnergy, 40);
      expect(
        state.currentEnergy,
        20,
        reason: 'cap raised, no energy granted for free',
      );
    });
  });

  group('idempotency', () {
    test(
      'the same adapter-issued transactionId is never granted twice, even '
      'across two separate purchaseProduct calls for the same product',
      () async {
        var callCount = 0;
        final fixedTxnAdapter = _FixedTransactionIdAdapter(
          transactionId: 'txn-fixed',
          onPurchase: () => callCount++,
        );
        final repository = buildRepository(adapter: fixedTxnAdapter);
        // Spend down first so the grant has headroom to be observable —
        // otherwise both calls would be silently capped to 0 and prove
        // nothing about whether the second one double-granted.
        await energyRepository.spendEnergy(
          userId: 'u1',
          amount: 8,
          requestId: 's0',
        );

        await repository.purchaseProduct(
          userId: 'u1',
          productId: 'energy_4',
          platform: PurchasePlatform.web,
        );
        await repository.purchaseProduct(
          userId: 'u1',
          productId: 'energy_4',
          platform: PurchasePlatform.web,
        );

        expect(callCount, 2, reason: 'the adapter is called twice...');
        // ...but only one grant took effect: 20 - 8 + 4 = 16, not 20.
        final state = await energyRepository.getEnergyState('u1');
        expect(state.currentEnergy, 16);
      },
    );
  });

  test('throws for an unknown productId', () async {
    final repository = buildRepository(adapter: const MockPurchaseAdapter());

    expect(
      () => repository.purchaseProduct(
        userId: 'u1',
        productId: 'not-a-real-product',
        platform: PurchasePlatform.web,
      ),
      throwsArgumentError,
    );
  });
}

/// Test-only [PurchaseAdapter] that always returns the same transaction
/// id — simulates a real store redelivering the same completed purchase
/// (e.g. an unacknowledged transaction resent after an app restart).
final class _FixedTransactionIdAdapter implements PurchaseAdapter {
  _FixedTransactionIdAdapter({
    required this.transactionId,
    required this.onPurchase,
  });

  final String transactionId;
  final void Function() onPurchase;

  @override
  Future<PurchaseAdapterResult> purchase({
    required String productId,
    required PurchasePlatform platform,
  }) async {
    onPurchase();
    return PurchaseAdapterResult(
      status: PurchaseResultStatus.completed,
      transactionId: transactionId,
    );
  }

  @override
  Future<List<PurchaseRecord>> restorePurchases({
    required String userId,
  }) async => const [];
}
