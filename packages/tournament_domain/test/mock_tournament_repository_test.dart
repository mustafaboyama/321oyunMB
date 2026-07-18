import 'package:test/test.dart';
import 'package:tournament_domain/tournament_domain.dart';

void main() {
  group('ticket ledger', () {
    test('balance starts at zero with no transactions', () async {
      final repository = MockTournamentRepository();
      expect(await repository.getTicketBalance('u1'), 0);
    });

    test('grantDailyFreeTickets credits the configured amount', () async {
      final repository = MockTournamentRepository(
        config: const TicketEconomyConfig(dailyFreeTickets: 3),
      );
      await repository.grantDailyFreeTickets('u1');
      expect(await repository.getTicketBalance('u1'), 3);
    });

    test(
      'balance is derived from the transaction ledger, not a single field',
      () async {
        final repository = MockTournamentRepository();
        await repository.grantDailyFreeTickets('u1');
        await repository.grantDailyFreeTickets('u1');
        final transactions = await repository.getTicketTransactions('u1');
        expect(transactions, hasLength(2));
        expect(await repository.getTicketBalance('u1'), 6);
      },
    );
  });

  group('enterTournament', () {
    test('spends tickets and records a debit transaction', () async {
      final repository = MockTournamentRepository();
      await repository.grantDailyFreeTickets('u1');
      await repository.enterTournament(
        tournamentId: 'tournament-1',
        userId: 'u1',
      );
      expect(await repository.getTicketBalance('u1'), 2);
    });

    test('throws when the user does not have enough tickets', () async {
      final repository = MockTournamentRepository();
      expect(
        () => repository.enterTournament(
          tournamentId: 'tournament-1',
          userId: 'u1',
        ),
        throwsStateError,
      );
    });
  });
}
