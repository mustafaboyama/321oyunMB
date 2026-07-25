import 'dart:convert';

import 'package:shared_models/shared_models.dart';

import '../domain/entities/energy_state.dart';
import '../domain/entities/energy_transaction.dart';
import '../domain/repositories/energy_repository.dart';
import '../domain/services/energy_regeneration.dart';

/// DEVELOPMENT-ONLY [EnergyRepository]. No real anti-tamper — "server
/// time" here is just `DateTime.now()`, isolated behind the optional
/// [now] parameter every method accepts so a real backend clock is a
/// one-line swap later (same seam as `daily_game_domain`'s
/// `istanbulDateOnly`). Energy states and the transaction ledger persist
/// through the injected [KeyValueStore] so state survives an app restart
/// the same way every other `Mock*` repository's mutable state does —
/// matches `MockDailyGameRepository`/`MockTournamentRepository`'s
/// persistence pattern.
final class MockEnergyRepository implements EnergyRepository {
  MockEnergyRepository({
    required KeyValueStore store,
    this.config = const EnergyEconomyConfig(),
  }) : _store = store; // ignore: prefer_initializing_formals

  static const _statesKey = 'energy_domain.energy_states';
  static const _transactionsKey = 'energy_domain.energy_transactions';

  final KeyValueStore _store;
  final EnergyEconomyConfig config;

  @override
  Future<EnergyState> getEnergyState(String userId, {DateTime? now}) async {
    final resolvedNow = now ?? DateTime.now();
    final states = await _readStates();
    final stored = states[userId];
    final baseline = stored ?? _seed(userId, resolvedNow);
    final resolved = resolveEnergyState(baseline, resolvedNow);

    if (stored == null || resolved != stored) {
      states[userId] = resolved;
      await _writeStates(states);
    }
    return resolved;
  }

  @override
  Future<EnergyState> spendEnergy({
    required String userId,
    required int amount,
    required String requestId,
    String? relatedMatchId,
    DateTime? now,
  }) async {
    final resolvedNow = now ?? DateTime.now();
    final transactions = await _readTransactions();
    final userTransactions = transactions[userId] ?? const [];

    final priorSpend = userTransactions.where(
      (t) =>
          t.requestId == requestId &&
          t.reason == EnergyTransactionReason.matchSpend,
    );
    if (priorSpend.isNotEmpty) {
      // Idempotent replay — don't debit a second time.
      return getEnergyState(userId, now: resolvedNow);
    }

    final states = await _readStates();
    final stored = states[userId] ?? _seed(userId, resolvedNow);
    final resolved = resolveEnergyState(stored, resolvedNow);
    if (resolved.currentEnergy < amount) {
      throw InsufficientEnergyException(
        available: resolved.currentEnergy,
        requiredAmount: amount,
      );
    }

    // If no regen timer was running (already full), spending restarts
    // it from this exact instant — spec: "2 enerji harcanmışsa ilk
    // enerji 30 dakika sonra, ikincisi 60 dakika sonra gelmeli" only
    // makes sense measured from the spend, not from whenever the user
    // last happened to read their balance while sitting at full.
    final wasFull = resolved.currentEnergy >= resolved.maxEnergy;
    final newState = EnergyState(
      userId: userId,
      currentEnergy: resolved.currentEnergy - amount,
      maxEnergy: resolved.maxEnergy,
      lastEnergyUpdateAt: wasFull ? resolvedNow : resolved.lastEnergyUpdateAt,
      nextEnergyAt: wasFull
          ? resolvedNow.add(resolved.regenerationInterval)
          : resolved.nextEnergyAt,
      membershipType: resolved.membershipType,
      regenerationInterval: resolved.regenerationInterval,
    );
    states[userId] = newState;
    await _writeStates(states);

    final transaction = _newTransaction(
      userId: userId,
      amount: -amount,
      reason: EnergyTransactionReason.matchSpend,
      relatedMatchId: relatedMatchId,
      requestId: requestId,
      createdAt: resolvedNow,
      sequence: userTransactions.length,
    );
    transactions[userId] = [...userTransactions, transaction];
    await _writeTransactions(transactions);

    return newState;
  }

  @override
  Future<EnergyState> refundEnergy({
    required String userId,
    required String requestId,
    DateTime? now,
  }) async {
    final resolvedNow = now ?? DateTime.now();
    final transactions = await _readTransactions();
    final userTransactions = transactions[userId] ?? const [];

    final spend = userTransactions.where(
      (t) =>
          t.requestId == requestId &&
          t.reason == EnergyTransactionReason.matchSpend,
    );
    if (spend.isEmpty) {
      // Nothing was ever spent under this requestId — safe no-op.
      return getEnergyState(userId, now: resolvedNow);
    }

    return grantEnergy(
      userId: userId,
      amount: -spend.first.amount,
      reason: EnergyTransactionReason.matchRefund,
      requestId: requestId,
      relatedMatchId: spend.first.relatedMatchId,
      now: resolvedNow,
    );
  }

  @override
  Future<EnergyState> grantEnergy({
    required String userId,
    required int amount,
    required EnergyTransactionReason reason,
    required String requestId,
    String? relatedMatchId,
    DateTime? now,
  }) async {
    final resolvedNow = now ?? DateTime.now();
    final transactions = await _readTransactions();
    final userTransactions = transactions[userId] ?? const [];

    final alreadyGranted = userTransactions.any(
      (t) => t.requestId == requestId && t.reason == reason,
    );
    if (alreadyGranted) {
      return getEnergyState(userId, now: resolvedNow);
    }

    final states = await _readStates();
    final stored = states[userId] ?? _seed(userId, resolvedNow);
    final resolved = resolveEnergyState(stored, resolvedNow);

    final headroom = resolved.maxEnergy - resolved.currentEnergy;
    final creditedAmount = amount < headroom ? amount : headroom;

    final newState = creditedAmount <= 0
        ? resolved
        : EnergyState(
            userId: userId,
            currentEnergy: resolved.currentEnergy + creditedAmount,
            maxEnergy: resolved.maxEnergy,
            lastEnergyUpdateAt: resolved.lastEnergyUpdateAt,
            nextEnergyAt:
                resolved.currentEnergy + creditedAmount >= resolved.maxEnergy
                ? null
                : resolved.nextEnergyAt,
            membershipType: resolved.membershipType,
            regenerationInterval: resolved.regenerationInterval,
          );
    states[userId] = newState;
    await _writeStates(states);

    // Recorded even when capped to 0 credited — so the idempotency guard
    // above still finds this [requestId]/[reason] on a retry (spec: the
    // reward must never push energy above the cap, but must also never
    // be grantable twice).
    final transaction = _newTransaction(
      userId: userId,
      amount: creditedAmount < 0 ? 0 : creditedAmount,
      reason: reason,
      relatedMatchId: relatedMatchId,
      requestId: requestId,
      createdAt: resolvedNow,
      sequence: userTransactions.length,
    );
    transactions[userId] = [...userTransactions, transaction];
    await _writeTransactions(transactions);

    return newState;
  }

  @override
  Future<EnergyState> setMaxEnergy({
    required String userId,
    required int maxEnergy,
    DateTime? now,
  }) async {
    final resolvedNow = now ?? DateTime.now();
    final states = await _readStates();
    final stored = states[userId] ?? _seed(userId, resolvedNow);
    final resolved = resolveEnergyState(stored, resolvedNow);

    // Same "restart the timer from this instant" rule `spendEnergy` uses
    // — a cap raise that gives a previously-capped-out user fresh
    // headroom must not resume counting from a stale `lastEnergyUpdateAt`
    // (see `spendEnergy`'s identical `wasFull` comment for why that would
    // otherwise flood-grant energy on the very next read).
    final wasFull = resolved.currentEnergy >= resolved.maxEnergy;
    final hasHeadroomNow = resolved.currentEnergy < maxEnergy;
    final newLastUpdateAt = (wasFull && hasHeadroomNow)
        ? resolvedNow
        : resolved.lastEnergyUpdateAt;

    final newState = EnergyState(
      userId: userId,
      currentEnergy: resolved.currentEnergy,
      maxEnergy: maxEnergy,
      lastEnergyUpdateAt: newLastUpdateAt,
      nextEnergyAt: hasHeadroomNow
          ? newLastUpdateAt.add(resolved.regenerationInterval)
          : null,
      membershipType: resolved.membershipType,
      regenerationInterval: resolved.regenerationInterval,
    );
    states[userId] = newState;
    await _writeStates(states);
    return newState;
  }

  EnergyState _seed(String userId, DateTime now) => EnergyState(
    userId: userId,
    currentEnergy: config.maxEnergy,
    maxEnergy: config.maxEnergy,
    lastEnergyUpdateAt: now,
    nextEnergyAt: null,
    membershipType: MembershipTier.standard,
    regenerationInterval: config.regenerationInterval,
  );

  EnergyTransaction _newTransaction({
    required String userId,
    required int amount,
    required EnergyTransactionReason reason,
    required String? relatedMatchId,
    required String requestId,
    required DateTime createdAt,
    required int sequence,
  }) => EnergyTransaction(
    transactionId: 'etxn-$userId-$sequence-${createdAt.microsecondsSinceEpoch}',
    userId: userId,
    amount: amount,
    reason: reason,
    relatedMatchId: relatedMatchId,
    requestId: requestId,
    createdAt: createdAt,
  );

  Future<Map<String, EnergyState>> _readStates() async {
    final raw = await _store.read(_statesKey);
    if (raw == null || raw.isEmpty) return {};
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return json.map(
      (userId, value) =>
          MapEntry(userId, _stateFromJson(value as Map<String, dynamic>)),
    );
  }

  Future<void> _writeStates(Map<String, EnergyState> states) {
    final json = states.map(
      (userId, state) => MapEntry(userId, _stateToJson(state)),
    );
    return _store.write(_statesKey, jsonEncode(json));
  }

  Map<String, dynamic> _stateToJson(EnergyState s) => {
    'userId': s.userId,
    'currentEnergy': s.currentEnergy,
    'maxEnergy': s.maxEnergy,
    'lastEnergyUpdateAt': s.lastEnergyUpdateAt.toIso8601String(),
    'nextEnergyAt': s.nextEnergyAt?.toIso8601String(),
    'membershipType': s.membershipType.name,
    'regenerationIntervalMicros': s.regenerationInterval.inMicroseconds,
  };

  EnergyState _stateFromJson(Map<String, dynamic> json) => EnergyState(
    userId: json['userId'] as String,
    currentEnergy: json['currentEnergy'] as int,
    maxEnergy: json['maxEnergy'] as int,
    lastEnergyUpdateAt: DateTime.parse(json['lastEnergyUpdateAt'] as String),
    nextEnergyAt: json['nextEnergyAt'] == null
        ? null
        : DateTime.parse(json['nextEnergyAt'] as String),
    membershipType: MembershipTier.values.byName(
      json['membershipType'] as String,
    ),
    regenerationInterval: Duration(
      microseconds: json['regenerationIntervalMicros'] as int,
    ),
  );

  Future<Map<String, List<EnergyTransaction>>> _readTransactions() async {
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
    Map<String, List<EnergyTransaction>> transactions,
  ) {
    final json = transactions.map(
      (userId, list) => MapEntry(userId, list.map(_transactionToJson).toList()),
    );
    return _store.write(_transactionsKey, jsonEncode(json));
  }

  Map<String, dynamic> _transactionToJson(EnergyTransaction t) => {
    'transactionId': t.transactionId,
    'userId': t.userId,
    'amount': t.amount,
    'reason': t.reason.name,
    'relatedMatchId': t.relatedMatchId,
    'requestId': t.requestId,
    'createdAt': t.createdAt.toIso8601String(),
  };

  EnergyTransaction _transactionFromJson(Map<String, dynamic> json) =>
      EnergyTransaction(
        transactionId: json['transactionId'] as String,
        userId: json['userId'] as String,
        amount: json['amount'] as int,
        reason: EnergyTransactionReason.values.byName(json['reason'] as String),
        relatedMatchId: json['relatedMatchId'] as String?,
        requestId: json['requestId'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
