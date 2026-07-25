import 'score_result.dart';

/// Pure function of `(answer, expected, elapsed, timeLimit) -> ScoreResult`
/// — no I/O, no client-only state. This matters for
/// `docs/game-rules.md`'s server-authoritative contract: the exact same
/// strategy classes can run again on a future server to validate or
/// recompute a result from submitted answers/timestamps.
abstract interface class ScoringStrategy<TAnswer, TExpected> {
  ScoreResult score({
    required TAnswer answer,
    required TExpected expected,
    required Duration elapsed,
    required Duration timeLimit,
  });
}

/// Shared speed-bonus curve: up to [maxBonusPoints] extra points, scaled
/// linearly by how much time was left when the answer was submitted.
int speedBonusPoints({
  required Duration elapsed,
  required Duration timeLimit,
  required int maxBonusPoints,
}) {
  if (timeLimit.inMilliseconds <= 0) return 0;
  final remainingRatio =
      1 - (elapsed.inMilliseconds / timeLimit.inMilliseconds).clamp(0, 1);
  return (maxBonusPoints * remainingRatio).round();
}

/// Yes/no accuracy + speed bonus (spec: One-Club Players and other
/// fast yes/no formats).
final class YesNoScoringStrategy implements ScoringStrategy<bool, bool> {
  const YesNoScoringStrategy({this.basePoints = 100, this.maxSpeedBonus = 50});

  final int basePoints;
  final int maxSpeedBonus;

  @override
  ScoreResult score({
    required bool answer,
    required bool expected,
    required Duration elapsed,
    required Duration timeLimit,
  }) {
    final isCorrect = answer == expected;
    final bonus = isCorrect
        ? speedBonusPoints(
            elapsed: elapsed,
            timeLimit: timeLimit,
            maxBonusPoints: maxSpeedBonus,
          )
        : 0;
    return ScoreResult(
      points: isCorrect ? basePoints + bonus : 0,
      maxPoints: basePoints + maxSpeedBonus,
      isCorrect: isCorrect,
    );
  }
}

/// Multiple-choice accuracy + speed bonus.
final class MultipleChoiceScoringStrategy
    implements ScoringStrategy<String, String> {
  const MultipleChoiceScoringStrategy({
    this.basePoints = 100,
    this.maxSpeedBonus = 50,
  });

  final int basePoints;
  final int maxSpeedBonus;

  @override
  ScoreResult score({
    required String answer,
    required String expected,
    required Duration elapsed,
    required Duration timeLimit,
  }) {
    final isCorrect = answer == expected;
    final bonus = isCorrect
        ? speedBonusPoints(
            elapsed: elapsed,
            timeLimit: timeLimit,
            maxBonusPoints: maxSpeedBonus,
          )
        : 0;
    return ScoreResult(
      points: isCorrect ? basePoints + bonus : 0,
      maxPoints: basePoints + maxSpeedBonus,
      isCorrect: isCorrect,
    );
  }
}

/// Partial scoring for ordering/drag-and-drop questions (spec: Transfer
/// Detective) — one point per item placed in its correct position,
/// independent of the other positions.
final class OrderingScoringStrategy
    implements ScoringStrategy<List<String>, List<String>> {
  const OrderingScoringStrategy({this.pointsPerCorrectPosition = 25});

  final int pointsPerCorrectPosition;

  @override
  ScoreResult score({
    required List<String> answer,
    required List<String> expected,
    required Duration elapsed,
    required Duration timeLimit,
  }) {
    var correctPositions = 0;
    for (var i = 0; i < expected.length && i < answer.length; i++) {
      if (answer[i] == expected[i]) correctPositions++;
    }
    return ScoreResult(
      points: correctPositions * pointsPerCorrectPosition,
      maxPoints: expected.length * pointsPerCorrectPosition,
      isCorrect: correctPositions == expected.length,
    );
  }
}

/// Closest-estimate scoring for numeric-guess questions (spec: Career
/// Breakpoint, Know the Value). Score decays linearly with relative
/// distance from the true value, reaching zero at or beyond
/// [tolerance] (e.g. `0.5` = 50% off or more scores nothing).
final class ClosestEstimateScoringStrategy
    implements ScoringStrategy<num, num> {
  const ClosestEstimateScoringStrategy({
    this.maxPoints = 100,
    this.tolerance = 0.5,
  });

  final int maxPoints;
  final double tolerance;

  @override
  ScoreResult score({
    required num answer,
    required num expected,
    required Duration elapsed,
    required Duration timeLimit,
  }) {
    if (expected == 0) {
      final isCorrect = answer == 0;
      return ScoreResult(
        points: isCorrect ? maxPoints : 0,
        maxPoints: maxPoints,
        isCorrect: isCorrect,
      );
    }
    final relativeError = ((answer - expected).abs() / expected.abs())
        .toDouble();
    final ratio = (1 - (relativeError / tolerance)).clamp(0, 1);
    final points = (maxPoints * ratio).round();
    return ScoreResult(
      points: points,
      maxPoints: maxPoints,
      isCorrect: answer == expected,
    );
  }
}
