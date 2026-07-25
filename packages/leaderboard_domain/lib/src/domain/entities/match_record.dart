import 'package:equatable/equatable.dart';

import 'rating_type.dart';

/// Which real-world situation produced a [MatchRecord] — covers the
/// special cases the product spec calls out explicitly (a draw, an
/// opponent abandoning/disconnecting, the match being cancelled outright)
/// without a separate ad-hoc boolean per case.
enum MatchRecordOutcome { decisive, draw, abandoned, cancelled }

/// The full audit record of one settled match — at least the fields the
/// product spec requires: matchId, gameId, mode, both players, their
/// ratings before/after, the score, the margin multiplier applied, which
/// strategy computed it, and when. Exactly one row per matchId, written
/// once — see `MatchSettlementRepository`'s idempotency guarantee.
final class MatchRecord extends Equatable {
  const MatchRecord({
    required this.matchId,
    required this.gameId,
    required this.mode,
    required this.playerAId,
    required this.playerBId,
    required this.playerARatingBefore,
    required this.playerBRatingBefore,
    required this.playerARatingAfter,
    required this.playerBRatingAfter,
    required this.scoreA,
    required this.scoreB,
    required this.marginMultiplier,
    required this.strategyType,
    required this.outcome,
    required this.settledAt,
  });

  final String matchId;
  final String gameId;
  final MatchMode mode;
  final String playerAId;
  final String playerBId;
  final int playerARatingBefore;
  final int playerBRatingBefore;

  /// Equal to the "before" value for an unranked match, an outcome of
  /// [MatchRecordOutcome.cancelled], or any match whose
  /// [EloDeltaStrategy.ratingType] is `null` — no rating ever moves in
  /// those cases.
  final int playerARatingAfter;
  final int playerBRatingAfter;
  final int scoreA;
  final int scoreB;
  final double marginMultiplier;

  /// The concrete `EloDeltaStrategy` runtime type name that produced
  /// this record (e.g. `'RankedEloStrategy'`), kept as a plain string so
  /// this entity has no dependency on the strategy classes themselves.
  final String strategyType;
  final MatchRecordOutcome outcome;
  final DateTime settledAt;

  @override
  List<Object?> get props => [
    matchId,
    gameId,
    mode,
    playerAId,
    playerBId,
    playerARatingBefore,
    playerBRatingBefore,
    playerARatingAfter,
    playerBRatingAfter,
    scoreA,
    scoreB,
    marginMultiplier,
    strategyType,
    outcome,
    settledAt,
  ];
}
