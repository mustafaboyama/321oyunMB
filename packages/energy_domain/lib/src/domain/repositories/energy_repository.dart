import '../entities/energy_state.dart';
import '../entities/energy_transaction.dart';

/// Thrown by [EnergyRepository.spendEnergy] when the resolved balance
/// (after applying any pending regeneration) is still below the
/// requested amount — the caller must not start the match.
final class InsufficientEnergyException implements Exception {
  const InsufficientEnergyException({
    required this.available,
    required this.requiredAmount,
  });

  final int available;
  final int requiredAmount;

  @override
  String toString() =>
      'InsufficientEnergyException(available: $available, '
      'required: $requiredAmount)';
}

/// Scaffolded contract for the energy economy. The only implementation is
/// [MockEnergyRepository] — in-memory/`KeyValueStore`-backed,
/// development-only, no real anti-tamper (see
/// `docs/economy.md`/`docs/security.md`). The client never computes or
/// submits a resulting balance — every method here takes an *intent*
/// (spend this much, grant this much) and returns the balance the
/// repository computed.
abstract interface class EnergyRepository {
  Future<EnergyState> getEnergyState(String userId, {DateTime? now});

  /// Debits [amount] energy, after first resolving any pending
  /// regeneration up to [now]. Throws [InsufficientEnergyException] if
  /// the resolved balance is still below [amount] — the caller must not
  /// create the match in that case. [requestId] makes this idempotent: a
  /// retried call with the same id (e.g. a client timeout that resends
  /// the same "create match" request) returns the state already produced
  /// by the first successful call instead of debiting a second time.
  Future<EnergyState> spendEnergy({
    required String userId,
    required int amount,
    required String requestId,
    String? relatedMatchId,
    DateTime? now,
  });

  /// Reverses a prior [spendEnergy] call with the same [requestId] —
  /// used when match creation fails after energy was already spent for
  /// it. Idempotent: a repeated refund for the same [requestId] is a
  /// no-op, and refunding a [requestId] with no matching prior spend is
  /// also a safe no-op (nothing to reverse).
  Future<EnergyState> refundEnergy({
    required String userId,
    required String requestId,
    DateTime? now,
  });

  /// Credits [amount] energy (e.g. a completed rewarded ad), capped at
  /// [EnergyState.maxEnergy] — the ledger row records the amount
  /// actually credited after the cap, never a nominal amount that would
  /// overstate the reward. [requestId] makes a duplicate ad-completion
  /// callback for the same [reason] a no-op.
  Future<EnergyState> grantEnergy({
    required String userId,
    required int amount,
    required EnergyTransactionReason reason,
    required String requestId,
    String? relatedMatchId,
    DateTime? now,
  });

  /// Overrides [EnergyState.maxEnergy] directly — an entitlement-driven
  /// cap change (e.g. Gold membership activating/expiring), not a
  /// resource grant or spend, so unlike every other mutation here this
  /// is not recorded as an [EnergyTransaction] row. [currentEnergy] is
  /// left untouched even if it ends up above the new [maxEnergy] —
  /// regeneration simply stays paused (see `resolveEnergyState`'s
  /// early-return guard) until a spend brings it back under the new cap;
  /// nothing here ever forcibly deletes energy.
  Future<EnergyState> setMaxEnergy({
    required String userId,
    required int maxEnergy,
    DateTime? now,
  });
}
