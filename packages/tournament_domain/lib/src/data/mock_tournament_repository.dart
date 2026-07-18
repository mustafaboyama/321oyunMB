import '../domain/entities/ticket_ledger.dart';
import '../domain/entities/tournament_entities.dart';
import '../domain/repositories/tournament_repository.dart';

/// DEVELOPMENT-ONLY in-memory [TournamentRepository]. No payments, no
/// server-side validation of entries/rewards — see `docs/security.md`.
final class MockTournamentRepository implements TournamentRepository {
  MockTournamentRepository({this.config = const TicketEconomyConfig()});

  final TicketEconomyConfig config;

  static const List<Tournament> _mockTournaments = [
    Tournament(
      id: 'tournament-1',
      name: 'Weekend Cup',
      entryTicketCost: 1,
      rounds: [TournamentRound(roundNumber: 1, gameId: 'transfer_detective')],
    ),
  ];

  final Map<String, List<TicketTransaction>> _transactionsByUserId = {};
  final List<TournamentEntry> _entries = [];
  int _idCounter = 0;

  @override
  Future<List<Tournament>> getTournaments() async => _mockTournaments;

  @override
  Future<TournamentEntry> enterTournament({
    required String tournamentId,
    required String userId,
  }) async {
    final tournament = _mockTournaments.firstWhere((t) => t.id == tournamentId);
    final balance = await getTicketBalance(userId);
    if (balance < tournament.entryTicketCost) {
      throw StateError('Insufficient ticket balance for user $userId');
    }
    _record(userId, -tournament.entryTicketCost, TicketTransactionType.spent);
    final entry = TournamentEntry(
      tournamentId: tournamentId,
      userId: userId,
      enteredAt: DateTime.now(),
    );
    _entries.add(entry);
    return entry;
  }

  @override
  Future<int> getTicketBalance(String userId) async {
    final transactions = _transactionsByUserId[userId] ?? const [];
    return transactions.fold<int>(0, (sum, t) => sum + t.amount);
  }

  @override
  Future<List<TicketTransaction>> getTicketTransactions(String userId) async =>
      List.of(_transactionsByUserId[userId] ?? const []);

  @override
  Future<TicketTransaction> grantDailyFreeTickets(String userId) async =>
      _record(userId, config.dailyFreeTickets, TicketTransactionType.dailyFree);

  TicketTransaction _record(
    String userId,
    int amount,
    TicketTransactionType type,
  ) {
    final transaction = TicketTransaction(
      id: 'txn-${_idCounter++}',
      userId: userId,
      amount: amount,
      type: type,
      occurredAt: DateTime.now(),
    );
    _transactionsByUserId.putIfAbsent(userId, () => []).add(transaction);
    return transaction;
  }
}
