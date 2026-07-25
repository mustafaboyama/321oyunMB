import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  group('YesNoScoringStrategy', () {
    const strategy = YesNoScoringStrategy(basePoints: 100, maxSpeedBonus: 50);

    test('awards base points plus speed bonus for a fast correct answer', () {
      final result = strategy.score(
        answer: true,
        expected: true,
        elapsed: Duration.zero,
        timeLimit: const Duration(seconds: 3),
      );
      expect(result.isCorrect, isTrue);
      expect(result.points, 150);
    });

    test('awards zero for an incorrect answer regardless of speed', () {
      final result = strategy.score(
        answer: false,
        expected: true,
        elapsed: Duration.zero,
        timeLimit: const Duration(seconds: 3),
      );
      expect(result.isCorrect, isFalse);
      expect(result.points, 0);
    });

    test('a slower correct answer earns a smaller bonus than a fast one', () {
      final fast = strategy.score(
        answer: true,
        expected: true,
        elapsed: const Duration(milliseconds: 100),
        timeLimit: const Duration(seconds: 3),
      );
      final slow = strategy.score(
        answer: true,
        expected: true,
        elapsed: const Duration(milliseconds: 2900),
        timeLimit: const Duration(seconds: 3),
      );
      expect(fast.points, greaterThan(slow.points));
    });
  });

  group('OrderingScoringStrategy', () {
    const strategy = OrderingScoringStrategy(pointsPerCorrectPosition: 25);

    test('awards full points for a perfect order', () {
      final result = strategy.score(
        answer: ['a', 'b', 'c'],
        expected: ['a', 'b', 'c'],
        elapsed: Duration.zero,
        timeLimit: const Duration(seconds: 30),
      );
      expect(result.isCorrect, isTrue);
      expect(result.points, 75);
      expect(result.maxPoints, 75);
    });

    test('awards partial credit for a partially correct order', () {
      final result = strategy.score(
        answer: ['a', 'c', 'b'],
        expected: ['a', 'b', 'c'],
        elapsed: Duration.zero,
        timeLimit: const Duration(seconds: 30),
      );
      expect(result.isCorrect, isFalse);
      expect(result.points, 25);
    });

    test('awards zero for a completely wrong order', () {
      final result = strategy.score(
        answer: ['c', 'a', 'b'],
        expected: ['a', 'b', 'c'],
        elapsed: Duration.zero,
        timeLimit: const Duration(seconds: 30),
      );
      expect(result.points, 0);
    });
  });

  group('ClosestEstimateScoringStrategy', () {
    const strategy = ClosestEstimateScoringStrategy(
      maxPoints: 100,
      tolerance: 0.5,
    );

    test('awards full points for an exact guess', () {
      final result = strategy.score(
        answer: 200,
        expected: 200,
        elapsed: Duration.zero,
        timeLimit: const Duration(seconds: 30),
      );
      expect(result.isCorrect, isTrue);
      expect(result.points, 100);
    });

    test('awards partial points for a close guess', () {
      final result = strategy.score(
        answer: 220,
        expected: 200,
        elapsed: Duration.zero,
        timeLimit: const Duration(seconds: 30),
      );
      expect(result.isCorrect, isFalse);
      expect(result.points, greaterThan(0));
      expect(result.points, lessThan(100));
    });

    test('awards zero once the error reaches the tolerance threshold', () {
      final result = strategy.score(
        answer: 400,
        expected: 200,
        elapsed: Duration.zero,
        timeLimit: const Duration(seconds: 30),
      );
      expect(result.points, 0);
    });

    test('a closer guess always scores at least as high as a farther one', () {
      final closer = strategy.score(
        answer: 210,
        expected: 200,
        elapsed: Duration.zero,
        timeLimit: const Duration(seconds: 30),
      );
      final farther = strategy.score(
        answer: 250,
        expected: 200,
        elapsed: Duration.zero,
        timeLimit: const Duration(seconds: 30),
      );
      expect(closer.points, greaterThanOrEqualTo(farther.points));
    });
  });
}
