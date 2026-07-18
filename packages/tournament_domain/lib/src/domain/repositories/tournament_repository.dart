import '../entities/ticket_ledger.dart';
import '../entities/tournament_entities.dart';

/// Scaffolded-only contract (spec §29). The only implementation is
/// [MockTournamentRepository] — in-memory, development-only, no payments.
abstract interface class TournamentRepository {
  Future<List<Tournament>> getTournaments();

  Future<TournamentEntry> enterTournament({
    required String tournamentId,
    required String userId,
  });

  Future<int> getTicketBalance(String userId);

  Future<List<TicketTransaction>> getTicketTransactions(String userId);

  Future<TicketTransaction> grantDailyFreeTickets(String userId);
}
