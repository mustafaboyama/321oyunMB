import 'dart:convert';

import 'package:shared_models/shared_models.dart';

import '../domain/entities/elo_config.dart';
import '../domain/entities/match_record.dart';
import '../domain/entities/rating_transaction.dart';
import '../domain/entities/rating_type.dart';
import '../domain/repositories/match_settlement_repository.dart';
import '../domain/services/elo_delta_strategy.dart';

const int _baselineRating = 1000;

/// DEVELOPMENT-ONLY [MatchSettlementRepository]. "Transactional" here
/// means exactly what it already means in every other Mock* repository
/// in this codebase: the idempotency check (has this matchId already
/// been settled?) happens before any mutation, and the whole
/// compute-apply-record sequence runs synchronously with no `await` gap
/// in between — not a real database transaction, since there is no real
/// database here yet.
final class MockMatchSettlementRepository implements MatchSettlementRepository {
  MockMatchSettlementRepository({
    required KeyValueStore store,
    this.config = const EloConfig(),
  }) : _store = store; // ignore: prefer_initializing_formals

  static const _matchRecordsKey = 'leaderboard_domain.match_records';
  static const _ratingTransactionsKey =
      'leaderboard_domain.rating_transactions';

  final KeyValueStore _store;
  final EloConfig config;

  @override
  Future<int> getCurrentRating({
    required String userId,
    required RatingType ratingType,
  }) async {
    final transactions = await _readTransactions();
    final userTransactions = transactions[userId] ?? const [];
    final relevant = userTransactions.where((t) => t.ratingType == ratingType);
    // Fold from the baseline rather than trusting any single row's
    // `ratingAfter` in isolation, so the ledger is always the single
    // source of truth for the current value.
    return _baselineRating + relevant.fold<int>(0, (sum, t) => sum + t.delta);
  }

  @override
  Future<List<MatchRecord>> getMatchRecordsForUser({
    required String userId,
    String? gameId,
  }) async {
    final records = await _readMatchRecords();
    return records.where((r) {
      final involvesUser = r.playerAId == userId || r.playerBId == userId;
      if (!involvesUser) return false;
      if (gameId != null && r.gameId != gameId) return false;
      return true;
    }).toList();
  }

  @override
  Future<MatchRecord?> getMatchRecord(String matchId) async {
    final records = await _readMatchRecords();
    for (final record in records) {
      if (record.matchId == matchId) return record;
    }
    return null;
  }

  @override
  Future<MatchRecord> settleMatch({
    required String matchId,
    required String gameId,
    required MatchMode mode,
    required String playerAId,
    required String playerBId,
    required int scoreA,
    required int scoreB,
    bool isDraw = false,
  }) async {
    final existing = await getMatchRecord(matchId);
    if (existing != null) return existing;

    return _settle(
      matchId: matchId,
      gameId: gameId,
      mode: mode,
      playerAId: playerAId,
      playerBId: playerBId,
      scoreA: scoreA,
      scoreB: scoreB,
      outcome: isDraw ? MatchRecordOutcome.draw : MatchRecordOutcome.decisive,
    );
  }

  @override
  Future<MatchRecord> abandonMatch({
    required String matchId,
    required String gameId,
    required MatchMode mode,
    required String playerAId,
    required String playerBId,
    required String abandonedByUserId,
  }) async {
    final existing = await getMatchRecord(matchId);
    if (existing != null) return existing;

    final aAbandoned = abandonedByUserId == playerAId;
    return _settle(
      matchId: matchId,
      gameId: gameId,
      mode: mode,
      playerAId: playerAId,
      playerBId: playerBId,
      scoreA: aAbandoned ? 0 : 1,
      scoreB: aAbandoned ? 1 : 0,
      outcome: MatchRecordOutcome.abandoned,
    );
  }

  @override
  Future<MatchRecord> cancelMatch({
    required String matchId,
    required String gameId,
    required MatchMode mode,
    required String playerAId,
    required String playerBId,
  }) async {
    final existing = await getMatchRecord(matchId);
    if (existing != null) return existing;

    final strategy = _strategyFor(mode);
    final ratingType = strategy.ratingType;
    final ratingA = ratingType == null
        ? _baselineRating
        : await getCurrentRating(userId: playerAId, ratingType: ratingType);
    final ratingB = ratingType == null
        ? _baselineRating
        : await getCurrentRating(userId: playerBId, ratingType: ratingType);

    final record = MatchRecord(
      matchId: matchId,
      gameId: gameId,
      mode: mode,
      playerAId: playerAId,
      playerBId: playerBId,
      playerARatingBefore: ratingA,
      playerBRatingBefore: ratingB,
      playerARatingAfter: ratingA,
      playerBRatingAfter: ratingB,
      scoreA: 0,
      scoreB: 0,
      marginMultiplier: 1.0,
      strategyType: strategy.runtimeType.toString(),
      outcome: MatchRecordOutcome.cancelled,
      settledAt: DateTime.now(),
    );
    await _appendMatchRecord(record);
    return record;
  }

  /// Shared by [settleMatch] and [abandonMatch] — both need the same
  /// rating-lookup/delta/ledger/record sequence, just with a different
  /// [outcome] and score pair. Assumes the idempotency check has already
  /// happened in the caller.
  Future<MatchRecord> _settle({
    required String matchId,
    required String gameId,
    required MatchMode mode,
    required String playerAId,
    required String playerBId,
    required int scoreA,
    required int scoreB,
    required MatchRecordOutcome outcome,
  }) async {
    final strategy = _strategyFor(mode);
    final ratingType = strategy.ratingType;

    final ratingABefore = ratingType == null
        ? _baselineRating
        : await getCurrentRating(userId: playerAId, ratingType: ratingType);
    final ratingBBefore = ratingType == null
        ? _baselineRating
        : await getCurrentRating(userId: playerBId, ratingType: ratingType);

    int deltaA;
    int deltaB;
    double marginMultiplier;

    if (outcome == MatchRecordOutcome.draw) {
      marginMultiplier = 1.0;
      deltaA = strategy.computeDelta(
        playerRating: ratingABefore,
        opponentRating: ratingBBefore,
        actualScore: 0.5,
        marginMultiplier: marginMultiplier,
      );
      deltaB = strategy.computeDelta(
        playerRating: ratingBBefore,
        opponentRating: ratingABefore,
        actualScore: 0.5,
        marginMultiplier: marginMultiplier,
      );
    } else {
      final aWon = scoreA >= scoreB;
      final winnerScore = aWon ? scoreA : scoreB;
      final loserScore = aWon ? scoreB : scoreA;
      // A forfeit/abandonment has no real score to measure a margin
      // from — always the neutral multiplier.
      marginMultiplier = outcome == MatchRecordOutcome.abandoned
          ? 1.0
          : config.marginMultiplierFor(
              relativeMargin(winnerScore: winnerScore, loserScore: loserScore),
            );
      final winnerRating = aWon ? ratingABefore : ratingBBefore;
      final loserRating = aWon ? ratingBBefore : ratingABefore;
      final winnerDelta = strategy.computeDelta(
        playerRating: winnerRating,
        opponentRating: loserRating,
        actualScore: 1.0,
        marginMultiplier: marginMultiplier,
      );
      // Exactly symmetric zero-sum: the loser's delta is the winner's
      // negated, not independently recomputed from the loser's own
      // expected score (which would drift by a rounding unit).
      final loserDelta = -winnerDelta;
      deltaA = aWon ? winnerDelta : loserDelta;
      deltaB = aWon ? loserDelta : winnerDelta;
    }

    final now = DateTime.now();
    final ratingAAfter = ratingABefore + deltaA;
    final ratingBAfter = ratingBBefore + deltaB;

    if (ratingType != null) {
      await _recordTransaction(
        userId: playerAId,
        ratingType: ratingType,
        matchId: matchId,
        delta: deltaA,
        ratingBefore: ratingABefore,
        ratingAfter: ratingAAfter,
        occurredAt: now,
      );
      await _recordTransaction(
        userId: playerBId,
        ratingType: ratingType,
        matchId: matchId,
        delta: deltaB,
        ratingBefore: ratingBBefore,
        ratingAfter: ratingBAfter,
        occurredAt: now,
      );
    }

    final record = MatchRecord(
      matchId: matchId,
      gameId: gameId,
      mode: mode,
      playerAId: playerAId,
      playerBId: playerBId,
      playerARatingBefore: ratingABefore,
      playerBRatingBefore: ratingBBefore,
      playerARatingAfter: ratingAAfter,
      playerBRatingAfter: ratingBAfter,
      scoreA: scoreA,
      scoreB: scoreB,
      marginMultiplier: marginMultiplier,
      strategyType: strategy.runtimeType.toString(),
      outcome: outcome,
      settledAt: now,
    );
    await _appendMatchRecord(record);
    return record;
  }

  EloDeltaStrategy _strategyFor(MatchMode mode) => switch (mode) {
    MatchMode.unranked => const UnrankedNoRatingStrategy(),
    MatchMode.ranked => RankedEloStrategy(kFactor: config.rankedKFactor),
    MatchMode.tournament => TournamentEloStrategy(
      kFactor: config.tournamentKFactor,
    ),
  };

  Future<void> _recordTransaction({
    required String userId,
    required RatingType ratingType,
    required String matchId,
    required int delta,
    required int ratingBefore,
    required int ratingAfter,
    required DateTime occurredAt,
  }) async {
    final transactions = await _readTransactions();
    final userTransactions = transactions[userId] ?? const [];
    final transaction = RatingTransaction(
      transactionId:
          'rtxn-$userId-${userTransactions.length}-${occurredAt.microsecondsSinceEpoch}',
      userId: userId,
      ratingType: ratingType,
      matchId: matchId,
      delta: delta,
      ratingBefore: ratingBefore,
      ratingAfter: ratingAfter,
      occurredAt: occurredAt,
    );
    transactions[userId] = [...userTransactions, transaction];
    await _writeTransactions(transactions);
  }

  Future<void> _appendMatchRecord(MatchRecord record) async {
    final records = await _readMatchRecords();
    records.add(record);
    await _writeMatchRecords(records);
  }

  Future<Map<String, List<RatingTransaction>>> _readTransactions() async {
    final raw = await _store.read(_ratingTransactionsKey);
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
    Map<String, List<RatingTransaction>> transactions,
  ) {
    final json = transactions.map(
      (userId, list) => MapEntry(userId, list.map(_transactionToJson).toList()),
    );
    return _store.write(_ratingTransactionsKey, jsonEncode(json));
  }

  Map<String, dynamic> _transactionToJson(RatingTransaction t) => {
    'transactionId': t.transactionId,
    'userId': t.userId,
    'ratingType': t.ratingType.name,
    'matchId': t.matchId,
    'delta': t.delta,
    'ratingBefore': t.ratingBefore,
    'ratingAfter': t.ratingAfter,
    'occurredAt': t.occurredAt.toIso8601String(),
  };

  RatingTransaction _transactionFromJson(Map<String, dynamic> json) =>
      RatingTransaction(
        transactionId: json['transactionId'] as String,
        userId: json['userId'] as String,
        ratingType: RatingType.values.byName(json['ratingType'] as String),
        matchId: json['matchId'] as String,
        delta: json['delta'] as int,
        ratingBefore: json['ratingBefore'] as int,
        ratingAfter: json['ratingAfter'] as int,
        occurredAt: DateTime.parse(json['occurredAt'] as String),
      );

  Future<List<MatchRecord>> _readMatchRecords() async {
    final raw = await _store.read(_matchRecordsKey);
    if (raw == null || raw.isEmpty) return [];
    final json = jsonDecode(raw) as List<dynamic>;
    return json
        .map((e) => _matchRecordFromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _writeMatchRecords(List<MatchRecord> records) {
    final json = records.map(_matchRecordToJson).toList();
    return _store.write(_matchRecordsKey, jsonEncode(json));
  }

  Map<String, dynamic> _matchRecordToJson(MatchRecord r) => {
    'matchId': r.matchId,
    'gameId': r.gameId,
    'mode': r.mode.name,
    'playerAId': r.playerAId,
    'playerBId': r.playerBId,
    'playerARatingBefore': r.playerARatingBefore,
    'playerBRatingBefore': r.playerBRatingBefore,
    'playerARatingAfter': r.playerARatingAfter,
    'playerBRatingAfter': r.playerBRatingAfter,
    'scoreA': r.scoreA,
    'scoreB': r.scoreB,
    'marginMultiplier': r.marginMultiplier,
    'strategyType': r.strategyType,
    'outcome': r.outcome.name,
    'settledAt': r.settledAt.toIso8601String(),
  };

  MatchRecord _matchRecordFromJson(Map<String, dynamic> json) => MatchRecord(
    matchId: json['matchId'] as String,
    gameId: json['gameId'] as String,
    mode: MatchMode.values.byName(json['mode'] as String),
    playerAId: json['playerAId'] as String,
    playerBId: json['playerBId'] as String,
    playerARatingBefore: json['playerARatingBefore'] as int,
    playerBRatingBefore: json['playerBRatingBefore'] as int,
    playerARatingAfter: json['playerARatingAfter'] as int,
    playerBRatingAfter: json['playerBRatingAfter'] as int,
    scoreA: json['scoreA'] as int,
    scoreB: json['scoreB'] as int,
    marginMultiplier: (json['marginMultiplier'] as num).toDouble(),
    strategyType: json['strategyType'] as String,
    outcome: MatchRecordOutcome.values.byName(json['outcome'] as String),
    settledAt: DateTime.parse(json['settledAt'] as String),
  );
}
