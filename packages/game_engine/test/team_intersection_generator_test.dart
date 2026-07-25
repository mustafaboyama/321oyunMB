import 'package:football_data/football_data.dart';
import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  final generator = TeamIntersectionGenerator(MockFootballDataProvider());

  test('shows exactly 5 distinct teams', () async {
    final question = await generator.generate(const MatchSeed(1));
    expect(question.teams, hasLength(shownTeamCount));
    expect(
      question.teams.map((t) => t.internalId).toSet(),
      hasLength(shownTeamCount),
    );
  });

  test(
    'the best answer always matches at least 2 of the shown clubs',
    () async {
      for (final seedValue in [1, 2, 3, 42, 999]) {
        final question = await generator.generate(MatchSeed(seedValue));
        expect(question.bestMatchCount, greaterThanOrEqualTo(2));
      }
    },
  );

  test('the same seed generates the same question', () async {
    final a = await generator.generate(const MatchSeed(7));
    final b = await generator.generate(const MatchSeed(7));
    expect(a.teams.map((t) => t.internalId), b.teams.map((t) => t.internalId));
    expect(a.bestAnswerPlayerId, b.bestAnswerPlayerId);
  });

  test('different seeds can produce different team sets', () async {
    final results = await Future.wait([
      for (var i = 0; i < 8; i++) generator.generate(MatchSeed(i)),
    ]);
    final distinctTeamSets = results
        .map((q) => q.teams.map((t) => t.internalId).toSet())
        .toSet();
    expect(distinctTeamSets.length, greaterThan(1));
  });

  group('TeamIntersectionScoringStrategy', () {
    const strategy = TeamIntersectionScoringStrategy();

    test('awards the base points for each match-count tier', () {
      for (final entry in {2: 15, 3: 40, 4: 80, 5: 150}.entries) {
        final result = strategy.score(
          matchCount: entry.key,
          elapsed: const Duration(seconds: 60),
          timeLimit: const Duration(seconds: 60),
        );
        expect(result.points, entry.value);
        expect(result.isCorrect, isTrue);
      }
    });

    test('awards a speed bonus, capped at maxSpeedBonus, for an instant '
        'answer', () {
      final result = strategy.score(
        matchCount: 2,
        elapsed: Duration.zero,
        timeLimit: const Duration(seconds: 60),
      );
      expect(result.points, 15 + 10);
    });

    test('a match count below 2 is the wrong-answer penalty, not a tier', () {
      final result = strategy.score(
        matchCount: 1,
        elapsed: Duration.zero,
        timeLimit: const Duration(seconds: 60),
      );
      expect(result.points, -5);
      expect(result.isCorrect, isFalse);
    });

    test('a match count of 0 (unrelated name) is also the wrong-answer '
        'penalty', () {
      final result = strategy.score(
        matchCount: 0,
        elapsed: Duration.zero,
        timeLimit: const Duration(seconds: 60),
      );
      expect(result.points, -5);
    });
  });
}
