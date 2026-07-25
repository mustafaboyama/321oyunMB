import 'dart:math' as math;

import '../entities/rating_type.dart';

/// Delta-based Elo computation. Unlike `RatingStrategy` (which returns an
/// absolute new rating), this returns a signed delta so a caller can
/// apply a margin multiplier and enforce an exactly symmetric zero-sum
/// change between two players before independently rounding each side —
/// `RatingStrategy`/`SimpleEloRatingStrategy` are unrelated and remain
/// untouched for any future single-value use; match settlement uses this
/// interface instead.
abstract interface class EloDeltaStrategy {
  /// The rating track this strategy affects, or `null` if it never
  /// touches any rating at all (see [UnrankedNoRatingStrategy]).
  RatingType? get ratingType;

  /// [actualScore] is `1.0` for a win, `0.0` for a loss, `0.5` for a
  /// draw. [marginMultiplier] must already be resolved by the caller
  /// (from `EloConfig.marginMultiplierFor`) — this method never reads
  /// config itself.
  int computeDelta({
    required int playerRating,
    required int opponentRating,
    required double actualScore,
    required double marginMultiplier,
  });
}

int _eloDelta({
  required int kFactor,
  required int playerRating,
  required int opponentRating,
  required double actualScore,
  required double marginMultiplier,
}) {
  final expectedScore =
      1 / (1 + math.pow(10, (opponentRating - playerRating) / 400));
  return (kFactor * (actualScore - expectedScore) * marginMultiplier).round();
}

/// Standard Elo delta: `K × (actualScore − expectedScore) × marginMultiplier`,
/// `expectedScore = 1 / (1 + 10^((opponentRating−playerRating)/400))`.
/// Affects only [RatingType.ranked] — a ranked match never touches
/// Tournament Elo.
final class RankedEloStrategy implements EloDeltaStrategy {
  const RankedEloStrategy({required this.kFactor});

  final int kFactor;

  @override
  RatingType? get ratingType => RatingType.ranked;

  @override
  int computeDelta({
    required int playerRating,
    required int opponentRating,
    required double actualScore,
    required double marginMultiplier,
  }) => _eloDelta(
    kFactor: kFactor,
    playerRating: playerRating,
    opponentRating: opponentRating,
    actualScore: actualScore,
    marginMultiplier: marginMultiplier,
  );
}

/// Same formula as [RankedEloStrategy], its own configured K-factor, and
/// an independent rating track ([RatingType.tournament]) — a tournament
/// match never affects Ranked Elo and vice versa.
final class TournamentEloStrategy implements EloDeltaStrategy {
  const TournamentEloStrategy({required this.kFactor});

  final int kFactor;

  @override
  RatingType? get ratingType => RatingType.tournament;

  @override
  int computeDelta({
    required int playerRating,
    required int opponentRating,
    required double actualScore,
    required double marginMultiplier,
  }) => _eloDelta(
    kFactor: kFactor,
    playerRating: playerRating,
    opponentRating: opponentRating,
    actualScore: actualScore,
    marginMultiplier: marginMultiplier,
  );
}

/// An unranked match never affects any rating (spec: "Derecesiz maç
/// hiçbir Elo'yu etkilemez") — always returns `0`, and [ratingType] is
/// `null` so a caller knows not to record a rating transaction at all.
final class UnrankedNoRatingStrategy implements EloDeltaStrategy {
  const UnrankedNoRatingStrategy();

  @override
  RatingType? get ratingType => null;

  @override
  int computeDelta({
    required int playerRating,
    required int opponentRating,
    required double actualScore,
    required double marginMultiplier,
  }) => 0;
}
