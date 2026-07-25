import 'dart:convert';

import 'package:daily_game_domain/daily_game_domain.dart';
import 'package:shared_models/shared_models.dart';

import '../domain/entities/ticket_ledger.dart';
import '../domain/entities/tournament_entities.dart';
import '../domain/repositories/tournament_repository.dart';

/// DEVELOPMENT-ONLY [TournamentRepository]. No payments, no real
/// server-side validation of entries/rewards — see `docs/security.md`.
/// Ticket ledger and tournament entries persist through the injected
/// [KeyValueStore] so state survives an app restart the same way every
/// other `Mock*` repository's mutable state does (see
/// `docs/architecture.md` §4) — matches `MockDailyGameRepository`'s
/// persistence pattern.
final class MockTournamentRepository implements TournamentRepository {
  MockTournamentRepository({
    required KeyValueStore store,
    this.config = const TicketEconomyConfig(),
  }) : _store = store; // ignore: prefer_initializing_formals

  static const _transactionsKey = 'tournament_domain.ticket_transactions';
  static const _entriesKey = 'tournament_domain.tournament_entries';

  final KeyValueStore _store;
  final TicketEconomyConfig config;

  static const List<Tournament> _mockTournaments = [
    Tournament(
      id: 'tournament-1',
      name: 'Weekend Cup',
      entryTicketCost: 1,
      rounds: [TournamentRound(roundNumber: 1, gameId: 'transfer_detective')],
    ),
  ];

  @override
  Future<List<Tournament>> getTournaments() async => _mockTournaments;

  @override
  Future<TournamentEntry> enterTournament({
    required String tournamentId,
    required String userId,
    required String requestId,
  }) async {
    final entries = await _readEntries();
    final replay = entries.where((e) => e.requestId == requestId);
    if (replay.isNotEmpty) return replay.first;

    final tournament = _mockTournaments.firstWhere((t) => t.id == tournamentId);
    final transactions = await _readTransactions();
    final userTransactions = transactions[userId] ?? const [];
    final now = DateTime.now();
    final summary = summarizeTickets(userTransactions, now);
    if (summary.totalTickets < tournament.entryTicketCost) {
      throw StateError('Insufficient ticket balance for user $userId');
    }

    await _spendFromPools(
      userId: userId,
      amount: tournament.entryTicketCost,
      transactions: transactions,
      now: now,
    );

    final entry = TournamentEntry(
      tournamentId: tournamentId,
      userId: userId,
      requestId: requestId,
      enteredAt: now,
    );
    entries.add(entry);
    await _writeEntries(entries);
    return entry;
  }

  @override
  Future<int> getTicketBalance(String userId) async {
    final transactions = await _readTransactions();
    return summarizeTickets(
      transactions[userId] ?? const [],
      DateTime.now(),
    ).totalTickets;
  }

  @override
  Future<TicketSummary> getTicketSummary(
    String userId, {
    DateTime? asOf,
  }) async {
    final transactions = await _readTransactions();
    return summarizeTickets(
      transactions[userId] ?? const [],
      asOf ?? DateTime.now(),
    );
  }

  @override
  Future<List<TicketTransaction>> getTicketTransactions(String userId) async {
    final transactions = await _readTransactions();
    return List.of(transactions[userId] ?? const []);
  }

  @override
  Future<TicketTransaction?> grantDailyFreeTickets(String userId) async {
    final transactions = await _readTransactions();
    final userTransactions = transactions[userId] ?? const [];
    final now = DateTime.now();
    final today = istanbulDateOnly(now);
    final alreadyGranted = userTransactions.any(
      (t) =>
          t.type == TicketTransactionType.dailyFree &&
          istanbulDateOnly(t.occurredAt) == today,
    );
    if (alreadyGranted) return null;

    final transaction = _newTransaction(
      userId: userId,
      amount: config.dailyFreeTickets,
      type: TicketTransactionType.dailyFree,
      pool: TicketPool.dailyFree,
      occurredAt: now,
      sequence: userTransactions.length,
    );
    transactions[userId] = [...userTransactions, transaction];
    await _writeTransactions(transactions);
    return transaction;
  }

  @override
  Future<TicketTransaction> grantPurchasedTickets({
    required String userId,
    required int amount,
    required String requestId,
  }) async {
    final transactions = await _readTransactions();
    final userTransactions = transactions[userId] ?? const [];

    // The store-issued requestId doubles as this transaction's ledger
    // id — a simple, sufficient idempotency check for a grant that (unlike
    // spend) never needs to be split across pools or looked up by any
    // other key.
    final existing = userTransactions.where((t) => t.id == requestId);
    if (existing.isNotEmpty) return existing.first;

    final transaction = TicketTransaction(
      id: requestId,
      userId: userId,
      amount: amount,
      type: TicketTransactionType.purchased,
      pool: TicketPool.persistent,
      occurredAt: DateTime.now(),
    );
    transactions[userId] = [...userTransactions, transaction];
    await _writeTransactions(transactions);
    return transaction;
  }

  @override
  Future<bool> grantEmailVerificationReward(String userId) async {
    final transactions = await _readTransactions();
    final userTransactions = transactions[userId] ?? const [];
    final alreadyGranted = userTransactions.any(
      (t) => t.type == TicketTransactionType.emailVerificationReward,
    );
    if (alreadyGranted) return false;

    final transaction = _newTransaction(
      userId: userId,
      amount: config.emailVerificationRewardTickets,
      type: TicketTransactionType.emailVerificationReward,
      pool: TicketPool.persistent,
      occurredAt: DateTime.now(),
      sequence: userTransactions.length,
    );
    transactions[userId] = [...userTransactions, transaction];
    await _writeTransactions(transactions);
    return true;
  }

  /// Debits [amount] tickets from [userId]'s daily-free balance first,
  /// then the persistent balance for any remainder — spec: "Kullanılacak
  /// bilet önce ücretsiz bakiyeden, ardından satın alınan bakiyeden
  /// düşülmeli." Written as up to two ledger rows (one per pool actually
  /// touched) so every row's [TicketPool] stays unambiguous.
  Future<void> _spendFromPools({
    required String userId,
    required int amount,
    required Map<String, List<TicketTransaction>> transactions,
    required DateTime now,
  }) async {
    final userTransactions = transactions[userId] ?? const [];
    final freeAvailable = dailyFreeTicketBalance(userTransactions, now);
    final fromFree = amount < freeAvailable ? amount : freeAvailable;
    final fromPersistent = amount - fromFree;

    final newRows = <TicketTransaction>[
      if (fromFree > 0)
        _newTransaction(
          userId: userId,
          amount: -fromFree,
          type: TicketTransactionType.spent,
          pool: TicketPool.dailyFree,
          occurredAt: now,
          sequence: userTransactions.length,
        ),
      if (fromPersistent > 0)
        _newTransaction(
          userId: userId,
          amount: -fromPersistent,
          type: TicketTransactionType.spent,
          pool: TicketPool.persistent,
          occurredAt: now,
          sequence: userTransactions.length + 1,
        ),
    ];
    transactions[userId] = [...userTransactions, ...newRows];
    await _writeTransactions(transactions);
  }

  TicketTransaction _newTransaction({
    required String userId,
    required int amount,
    required TicketTransactionType type,
    required TicketPool pool,
    required DateTime occurredAt,
    required int sequence,
  }) => TicketTransaction(
    id: 'txn-$userId-$sequence-${occurredAt.microsecondsSinceEpoch}',
    userId: userId,
    amount: amount,
    type: type,
    pool: pool,
    occurredAt: occurredAt,
  );

  Future<Map<String, List<TicketTransaction>>> _readTransactions() async {
    final raw = await _store.read(_transactionsKey);
    if (raw == null || raw.isEmpty) return {};
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return json.map(
      (userId, value) => MapEntry(
        userId,
        (value as List<dynamic>)
            .map((e) => _transactionFromJson(e as Map<String, dynamic>))
            .toList(),
      ),
    );
  }

  Future<void> _writeTransactions(
    Map<String, List<TicketTransaction>> transactions,
  ) {
    final json = transactions.map(
      (userId, list) => MapEntry(userId, list.map(_transactionToJson).toList()),
    );
    return _store.write(_transactionsKey, jsonEncode(json));
  }

  Map<String, dynamic> _transactionToJson(TicketTransaction t) => {
    'id': t.id,
    'userId': t.userId,
    'amount': t.amount,
    'type': t.type.name,
    'pool': t.pool.name,
    'occurredAt': t.occurredAt.toIso8601String(),
  };

  TicketTransaction _transactionFromJson(Map<String, dynamic> json) =>
      TicketTransaction(
        id: json['id'] as String,
        userId: json['userId'] as String,
        amount: json['amount'] as int,
        type: TicketTransactionType.values.byName(json['type'] as String),
        pool: TicketPool.values.byName(json['pool'] as String),
        occurredAt: DateTime.parse(json['occurredAt'] as String),
      );

  Future<List<TournamentEntry>> _readEntries() async {
    final raw = await _store.read(_entriesKey);
    if (raw == null || raw.isEmpty) return [];
    final json = jsonDecode(raw) as List<dynamic>;
    return json.map((e) => _entryFromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> _writeEntries(List<TournamentEntry> entries) {
    final json = entries.map(_entryToJson).toList();
    return _store.write(_entriesKey, jsonEncode(json));
  }

  Map<String, dynamic> _entryToJson(TournamentEntry e) => {
    'tournamentId': e.tournamentId,
    'userId': e.userId,
    'requestId': e.requestId,
    'enteredAt': e.enteredAt.toIso8601String(),
  };

  TournamentEntry _entryFromJson(Map<String, dynamic> json) => TournamentEntry(
    tournamentId: json['tournamentId'] as String,
    userId: json['userId'] as String,
    requestId: json['requestId'] as String,
    enteredAt: DateTime.parse(json['enteredAt'] as String),
  );
}
