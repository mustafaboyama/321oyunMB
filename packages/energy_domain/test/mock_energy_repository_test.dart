import 'package:energy_domain/energy_domain.dart';
import 'package:shared_models/shared_models.dart';
import 'package:test/test.dart';

void main() {
  MockEnergyRepository buildRepository({
    KeyValueStore? store,
    EnergyEconomyConfig? config,
  }) => MockEnergyRepository(
    store: store ?? InMemoryKeyValueStore(),
    config: config ?? const EnergyEconomyConfig(),
  );

  final baseTime = DateTime.utc(2026, 1, 1, 12);

  group('getEnergyState', () {
    test('a new user is seeded at max energy, standard membership', () async {
      final repository = buildRepository();
      final state = await repository.getEnergyState('u1', now: baseTime);

      expect(state.currentEnergy, 20);
      expect(state.maxEnergy, 20);
      expect(state.membershipType, MembershipTier.standard);
      expect(state.nextEnergyAt, isNull);
    });
  });

  group('spendEnergy', () {
    test('debits the requested amount and records a ledger row', () async {
      final repository = buildRepository();
      final state = await repository.spendEnergy(
        userId: 'u1',
        amount: 4,
        requestId: 'match-1',
        relatedMatchId: 'match-1',
        now: baseTime,
      );

      expect(state.currentEnergy, 16);
    });

    test(
      'throws InsufficientEnergyException without debiting anything',
      () async {
        final repository = buildRepository();
        await repository.spendEnergy(
          userId: 'u1',
          amount: 20,
          requestId: 'drain',
          now: baseTime,
        ); // now at 0

        expect(
          () => repository.spendEnergy(
            userId: 'u1',
            amount: 1,
            requestId: 'match-2',
            now: baseTime,
          ),
          throwsA(isA<InsufficientEnergyException>()),
        );
        final state = await repository.getEnergyState('u1', now: baseTime);
        expect(state.currentEnergy, 0);
      },
    );

    test('is idempotent — a retried call with the same requestId does not '
        'double-deduct', () async {
      final repository = buildRepository();
      final first = await repository.spendEnergy(
        userId: 'u1',
        amount: 4,
        requestId: 'match-1',
        now: baseTime,
      );
      final retried = await repository.spendEnergy(
        userId: 'u1',
        amount: 4,
        requestId: 'match-1',
        now: baseTime.add(const Duration(seconds: 5)),
      );

      expect(retried.currentEnergy, first.currentEnergy);
      expect(retried.currentEnergy, 16);
    });

    test('spending from a full balance restarts the regen timer at the '
        'spend instant, so the first point returns 30 minutes after the '
        'spend, not from whenever the balance was last read', () async {
      final repository = buildRepository();
      // Read once well before spending, to prove the *old* read time
      // is not what the timer resets to.
      await repository.getEnergyState('u1', now: baseTime);

      final spendTime = baseTime.add(const Duration(hours: 5));
      await repository.spendEnergy(
        userId: 'u1',
        amount: 2,
        requestId: 'match-1',
        now: spendTime,
      );

      final justBefore30 = await repository.getEnergyState(
        'u1',
        now: spendTime.add(const Duration(minutes: 29)),
      );
      expect(justBefore30.currentEnergy, 18);

      final at30 = await repository.getEnergyState(
        'u1',
        now: spendTime.add(const Duration(minutes: 30)),
      );
      expect(at30.currentEnergy, 19);
    });
  });

  group('refundEnergy', () {
    test('reverses a prior spend for the same requestId', () async {
      final repository = buildRepository();
      await repository.spendEnergy(
        userId: 'u1',
        amount: 4,
        requestId: 'match-1',
        now: baseTime,
      );

      final refunded = await repository.refundEnergy(
        userId: 'u1',
        requestId: 'match-1',
        now: baseTime,
      );

      expect(refunded.currentEnergy, 20);
    });

    test('is idempotent — refunding the same requestId twice does not '
        'double-credit', () async {
      final repository = buildRepository();
      await repository.spendEnergy(
        userId: 'u1',
        amount: 4,
        requestId: 'match-1',
        now: baseTime,
      );
      await repository.refundEnergy(
        userId: 'u1',
        requestId: 'match-1',
        now: baseTime,
      );
      final secondRefund = await repository.refundEnergy(
        userId: 'u1',
        requestId: 'match-1',
        now: baseTime,
      );

      expect(secondRefund.currentEnergy, 20);
    });

    test(
      'refunding a requestId with no matching spend is a safe no-op',
      () async {
        final repository = buildRepository();
        final state = await repository.refundEnergy(
          userId: 'u1',
          requestId: 'never-spent',
          now: baseTime,
        );
        expect(state.currentEnergy, 20);
      },
    );
  });

  group('grantEnergy', () {
    test('credits the requested amount', () async {
      final repository = buildRepository();
      await repository.spendEnergy(
        userId: 'u1',
        amount: 4,
        requestId: 'match-1',
        now: baseTime,
      );

      final state = await repository.grantEnergy(
        userId: 'u1',
        amount: 4,
        reason: EnergyTransactionReason.adReward,
        requestId: 'ad-1',
        now: baseTime,
      );

      expect(state.currentEnergy, 20);
    });

    test('never credits above maxEnergy', () async {
      final repository = buildRepository();
      final state = await repository.grantEnergy(
        userId: 'u1',
        amount: 4,
        reason: EnergyTransactionReason.adReward,
        requestId: 'ad-1',
        now: baseTime,
      );

      expect(state.currentEnergy, 20);
    });

    test(
      'is idempotent — the same ad-completion requestId cannot grant twice',
      () async {
        final repository = buildRepository();
        await repository.spendEnergy(
          userId: 'u1',
          amount: 8,
          requestId: 'match-1',
          now: baseTime,
        );

        await repository.grantEnergy(
          userId: 'u1',
          amount: 4,
          reason: EnergyTransactionReason.adReward,
          requestId: 'ad-1',
          now: baseTime,
        );
        final retried = await repository.grantEnergy(
          userId: 'u1',
          amount: 4,
          reason: EnergyTransactionReason.adReward,
          requestId: 'ad-1',
          now: baseTime,
        );

        expect(retried.currentEnergy, 16); // 20 - 8 + 4, granted only once
      },
    );
  });

  group('persistence', () {
    test('energy state and ledger survive being reloaded from the same '
        'underlying store (simulates an app hot-restart)', () async {
      final store = InMemoryKeyValueStore();
      final first = MockEnergyRepository(store: store);
      await first.spendEnergy(
        userId: 'u1',
        amount: 4,
        requestId: 'match-1',
        now: baseTime,
      );

      final reloaded = MockEnergyRepository(store: store);
      final state = await reloaded.getEnergyState('u1', now: baseTime);
      expect(state.currentEnergy, 16);

      final retried = await reloaded.spendEnergy(
        userId: 'u1',
        amount: 4,
        requestId: 'match-1',
        now: baseTime,
      );
      expect(
        retried.currentEnergy,
        16,
        reason: 'idempotency survives reload too',
      );
    });
  });
}
