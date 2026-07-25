import '../../engine/score_result.dart';
import '../../engine/scoring_strategy.dart';

/// Team Intersection's scoring doesn't fit [ScoringStrategy]'s
/// answer-vs-expected shape (there is no single "expected" value — any
/// player matching >= 2 of the 5 shown clubs scores, weighted by *how
/// many* they match), so this is its own standalone strategy rather than
/// an implementation of that interface.
final class TeamIntersectionScoringStrategy {
  const TeamIntersectionScoringStrategy({
    this.pointsByMatchCount = const {2: 15, 3: 40, 4: 80, 5: 150},
    this.maxSpeedBonus = 10,
    this.wrongAnswerPenalty = -5,
  });

  /// Base points keyed by how many of the 5 shown clubs the submitted
  /// player matched — a match count below the lowest key (2) is not a
  /// scorable answer at all, see [wrongAnswerPenalty].
  final Map<int, int> pointsByMatchCount;

  final int maxSpeedBonus;

  /// Applied for a submission that doesn't reach even a 2-club match
  /// (spec-inspired: a wrong/unrelated name should cost something, not
  /// be a free no-op guess).
  final int wrongAnswerPenalty;

  /// Exposed so a timeout path (no submission at all) can report a
  /// [ScoreResult] with a correct, consistent `maxPoints` without
  /// duplicating this formula.
  int get maxPoints =>
      pointsByMatchCount.values.reduce((a, b) => a > b ? a : b) + maxSpeedBonus;

  ScoreResult score({
    required int matchCount,
    required Duration elapsed,
    required Duration timeLimit,
  }) {
    final basePoints = pointsByMatchCount[matchCount];
    if (basePoints == null) {
      return ScoreResult(
        points: wrongAnswerPenalty,
        maxPoints: maxPoints,
        isCorrect: false,
      );
    }
    final bonus = speedBonusPoints(
      elapsed: elapsed,
      timeLimit: timeLimit,
      maxBonusPoints: maxSpeedBonus,
    );
    return ScoreResult(
      points: basePoints + bonus,
      maxPoints: maxPoints,
      isCorrect: true,
    );
  }
}
