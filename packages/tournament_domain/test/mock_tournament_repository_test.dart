import 'package:shared_models/shared_models.dart';
import 'package:test/test.dart';
import 'package:tournament_domain/tournament_domain.dart';

void main() {
  MockTournamentRepository buildRepository({TicketEconomyConfig? config}) =>
      MockTournamentRepository(
        store: InMemoryKeyValueStore(),
        config: config ?? const TicketEconomyConfig(),
      );

  group('ticket ledger', () {
    test('balance starts at zero with no transactions', () async {
      final repository = buildRepository();
      expect(await repository.getTicketBalance('u1'), 0);
    });

    test('grantDailyFreeTickets credits the configured amount', () async {
      final repository = buildRepository(
        config: const TicketEconomyConfig(dailyFreeTickets: 3),
      );
      await repository.grantDailyFreeTickets('u1');
      expect(await repository.getTicketBalance('u1'), 3);
    });

    test(
      'grantDailyFreeTickets is idempotent per Istanbul calendar day — a '
      'second call the same day grants nothing more and returns null',
      () async {
        final repository = buildRepository();
        final first = await repository.grantDailyFreeTickets('u1');
        expect(first, isNotNull);

        final second = await repository.grantDailyFreeTickets('u1');

        expect(second, isNull);
        expect(await repository.getTicketBalance('u1'), 3);
        expect(await repository.getTicketTransactions('u1'), hasLength(1));
      },
    );

    test(
      'balance is derived from the transaction ledger, not a single field',
      () async {
        final repository = buildRepository();
        await repository.grantDailyFreeTickets('u1');
        final transactions = await repository.getTicketTransactions('u1');
        expect(transactions, hasLength(1));
        expect(await repository.getTicketBalance('u1'), 3);
      },
    );

    test(
      'a daily-free grant from a previous day is worth 0 today (no stored '
      'balance field survives the reset, only date-scoped ledger rows)',
      () async {
        final yesterday = DateTime.now().subtract(const Duration(days: 1));
        final summary = summarizeTickets([
          TicketTransaction(
            id: 'txn-old',
            userId: 'u1',
            amount: 3,
            type: TicketTransactionType.dailyFree,
            pool: TicketPool.dailyFree,
            occurredAt: yesterday,
          ),
        ], DateTime.now());

        expect(summary.dailyFreeTickets, 0);
      },
    );

    test('purchased/reward tickets are persistent and survive a would-be '
        'daily reset, unlike the daily-free pool', () async {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final transactions = [
        TicketTransaction(
          id: 'txn-purchase',
          userId: 'u1',
          amount: 5,
          type: TicketTransactionType.purchased,
          pool: TicketPool.persistent,
          occurredAt: yesterday,
        ),
      ];

      final summary = summarizeTickets(transactions, DateTime.now());

      expect(summary.persistentTickets, 5);
      expect(summary.totalTickets, 5);
    });

    test('getTicketSummary splits free vs. persistent tickets', () async {
      final repository = buildRepository();
      await repository.grantDailyFreeTickets('u1');
      await repository.grantEmailVerificationReward('u1');

      final summary = await repository.getTicketSummary('u1');

      expect(summary.dailyFreeTickets, 3);
      expect(summary.persistentTickets, 1);
      expect(summary.totalTickets, 4);
    });
  });

  group('enterTournament', () {
    test('spends tickets and records a debit transaction', () async {
      final repository = buildRepository();
      await repository.grantDailyFreeTickets('u1');
      await repository.enterTournament(
        tournamentId: 'tournament-1',
        userId: 'u1',
        requestId: 'req-1',
      );
      expect(await repository.getTicketBalance('u1'), 2);
    });

    test('spends the daily-free pool before the persistent pool', () async {
      final repository = buildRepository();
      await repository.grantDailyFreeTickets('u1'); // +3 dailyFree
      await repository.grantEmailVerificationReward('u1'); // +1 persistent

      await repository.enterTournament(
        tournamentId: 'tournament-1',
        userId: 'u1',
        requestId: 'req-1',
      ); // -1, should come from dailyFree, not persistent

      final summary = await repository.getTicketSummary('u1');
      expect(summary.dailyFreeTickets, 2);
      expect(summary.persistentTickets, 1);
    });

    test('throws when the user does not have enough tickets', () async {
      final repository = buildRepository();
      expect(
        () => repository.enterTournament(
          tournamentId: 'tournament-1',
          userId: 'u1',
          requestId: 'req-1',
        ),
        throwsStateError,
      );
    });

    test('is idempotent — a retried call with the same requestId returns the '
        'same entry and does not double-spend', () async {
      final repository = buildRepository();
      await repository.grantDailyFreeTickets('u1');

      final first = await repository.enterTournament(
        tournamentId: 'tournament-1',
        userId: 'u1',
        requestId: 'req-1',
      );
      final retried = await repository.enterTournament(
        tournamentId: 'tournament-1',
        userId: 'u1',
        requestId: 'req-1',
      );

      expect(retried, equals(first));
      expect(await repository.getTicketBalance('u1'), 2);
    });
  });

  group('grantEmailVerificationReward', () {
    test('credits the configured amount on first grant', () async {
      final repository = buildRepository(
        config: const TicketEconomyConfig(emailVerificationRewardTickets: 1),
      );
      final granted = await repository.grantEmailVerificationReward('u1');
      expect(granted, isTrue);
      expect(await repository.getTicketBalance('u1'), 1);
    });

    test(
      'is idempotent — a second call for the same user grants nothing '
      'more, simulating a duplicate link click / repeated app open',
      () async {
        final repository = buildRepository();
        await repository.grantEmailVerificationReward('u1');

        final grantedAgain = await repository.grantEmailVerificationReward(
          'u1',
        );

        expect(grantedAgain, isFalse);
        expect(await repository.getTicketBalance('u1'), 1);
        expect(await repository.getTicketTransactions('u1'), hasLength(1));
      },
    );

    test(
      'is per-user — one user granting it does not affect another',
      () async {
        final repository = buildRepository();
        await repository.grantEmailVerificationReward('u1');

        final grantedForU2 = await repository.grantEmailVerificationReward(
          'u2',
        );

        expect(grantedForU2, isTrue);
        expect(await repository.getTicketBalance('u2'), 1);
      },
    );

    test('records the transaction under a dedicated ledger type, not the '
        'generic "reward" type', () async {
      final repository = buildRepository();
      await repository.grantEmailVerificationReward('u1');

      final transactions = await repository.getTicketTransactions('u1');

      expect(
        transactions.single.type,
        TicketTransactionType.emailVerificationReward,
      );
    });
  });

  group('persistence', () {
    test('ticket ledger and tournament entries survive being reloaded from '
        'the same underlying store (simulates an app hot-restart)', () async {
      final store = InMemoryKeyValueStore();
      final first = MockTournamentRepository(store: store);
      await first.grantDailyFreeTickets('u1');
      await first.enterTournament(
        tournamentId: 'tournament-1',
        userId: 'u1',
        requestId: 'req-1',
      );

      final reloaded = MockTournamentRepository(store: store);
      expect(await reloaded.getTicketBalance('u1'), 2);

      final replay = await reloaded.enterTournament(
        tournamentId: 'tournament-1',
        userId: 'u1',
        requestId: 'req-1',
      );
      expect(replay.requestId, 'req-1');
      expect(await reloaded.getTicketBalance('u1'), 2);
    });
  });
}
