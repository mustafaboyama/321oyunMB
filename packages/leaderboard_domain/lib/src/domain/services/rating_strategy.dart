import 'dart:math' as math;

/// Outcome of a single rated match, from one player's perspective.
enum MatchOutcomeForRating { win, loss, draw }

/// Provider-independent rating computation contract (spec §24: "Create a
/// RatingStrategy interface so Glicko-2 or another system can be used
/// later" — classic Elo must not be hardcoded as the only option). Every
/// rating type (general, per-game, seasonal, tournament) uses the same
/// interface; which concrete strategy backs each is a configuration
/// choice, not a code change.
///
/// A real implementation must run server-side — the client must never be
/// trusted to compute or report its own new rating (see
/// `docs/security.md`).
abstract interface class RatingStrategy {
  /// Returns the player's new rating after one match result against an
  /// opponent rated [opponentRating].
  int computeNewRating({
    required int currentRating,
    required int opponentRating,
    required MatchOutcomeForRating outcome,
  });
}

/// One example implementation (classic Elo) — provided so the interface
/// is exercisable in development, not as an endorsed production default.
/// A future decision on Glicko-2 vs. another system is unresolved (see
/// `docs/unresolved-decisions.md`).
final class SimpleEloRatingStrategy implements RatingStrategy {
  const SimpleEloRatingStrategy({this.kFactor = 32});

  final int kFactor;

  @override
  int computeNewRating({
    required int currentRating,
    required int opponentRating,
    required MatchOutcomeForRating outcome,
  }) {
    final expectedScore =
        1 / (1 + math.pow(10, (opponentRating - currentRating) / 400));
    final actualScore = switch (outcome) {
      MatchOutcomeForRating.win => 1.0,
      MatchOutcomeForRating.loss => 0.0,
      MatchOutcomeForRating.draw => 0.5,
    };
    return (currentRating + kFactor * (actualScore - expectedScore)).round();
  }
}
