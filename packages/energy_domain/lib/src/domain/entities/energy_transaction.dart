import 'package:equatable/equatable.dart';

/// Every change to a user's energy balance — spend, refund, ad reward, or
/// the initial seed — is recorded as one of these (spec: a central
/// ledger-style economy service, rows carrying at least `transactionId,
/// userId, resourceType, amount, reason, relatedMatchId, createdAt`).
/// There is no `regenerated` reason: passive regeneration is pure
/// computation (`resolveEnergyState`), not a caller-initiated action, so
/// it is never separately ledgered — the state's own
/// `lastEnergyUpdateAt`/`currentEnergy` fields are the record of it.
enum EnergyTransactionReason {
  matchSpend,
  matchRefund,
  adReward,
  dailySeed,
  purchased,
}

final class EnergyTransaction extends Equatable {
  const EnergyTransaction({
    required this.transactionId,
    required this.userId,
    required this.amount,
    required this.reason,
    this.relatedMatchId,
    required this.requestId,
    required this.createdAt,
  });

  final String transactionId;
  final String userId;

  /// Positive for credits (ad reward, refund), negative for debits
  /// (match spend). May be `0` for a grant that arrived while already at
  /// [EnergyTransactionReason.adReward]-capped max energy — still
  /// recorded so the [requestId] idempotency guard has a row to find on
  /// a retry (spec: the reward must never push energy above the cap, but
  /// must also never be grantable twice).
  final int amount;
  final EnergyTransactionReason reason;

  /// The match this spend/refund was for — `null` for ad-reward and
  /// seed rows, which aren't tied to any one match.
  final String? relatedMatchId;

  /// The idempotency key the caller supplied — see
  /// `EnergyRepository.spendEnergy`'s doc comment. A retried request
  /// with the same [requestId] and [reason] is recognized here instead
  /// of being processed a second time.
  final String requestId;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    transactionId,
    userId,
    amount,
    reason,
    relatedMatchId,
    requestId,
    createdAt,
  ];
}
