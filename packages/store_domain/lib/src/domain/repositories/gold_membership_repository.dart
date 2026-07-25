import 'package:equatable/equatable.dart';

/// A user's resolved Gold status at a point in time — always derived
/// fresh from the activation ledger + the current instant, never a
/// stored boolean that could drift stale (same "derive, don't store"
/// philosophy already used for ticket/energy balances in this app).
final class GoldMembershipState extends Equatable {
  const GoldMembershipState({
    required this.userId,
    required this.isActive,
    required this.expiresAt,
  });

  final String userId;
  final bool isActive;

  /// The latest known expiry across every activation, or `null` if Gold
  /// has never been purchased. May be in the past — that alone is what
  /// makes [isActive] `false`; this field is never cleared on expiry so
  /// "when did it lapse" stays answerable.
  final DateTime? expiresAt;

  @override
  List<Object?> get props => [userId, isActive, expiresAt];
}

/// Scaffolded contract for Gold membership entitlement. The only
/// implementation is [MockGoldMembershipRepository] — in-memory/
/// `KeyValueStore`-backed, development-only, no real store integration.
/// Deliberately does **not** know about energy caps — syncing
/// [EnergyState.maxEnergy] to the resolved Gold status is an app-layer
/// concern (see `energyStateProvider`), the same "reconcile-then-read"
/// shape already used for the daily free-ticket grant.
abstract interface class GoldMembershipRepository {
  Future<GoldMembershipState> getStatus(String userId, {DateTime? now});

  /// Extends/starts a Gold membership through [expiresAt]. Idempotent
  /// via [requestId] — a retried grant (e.g. a replayed purchase
  /// callback) never stacks a duplicate activation. Buying Gold again
  /// before the current period ends simply records another activation;
  /// the resolved [GoldMembershipState.expiresAt] is always the latest
  /// of every activation, so a renewal naturally extends coverage.
  Future<GoldMembershipState> activateGold({
    required String userId,
    required DateTime expiresAt,
    required String requestId,
  });
}
