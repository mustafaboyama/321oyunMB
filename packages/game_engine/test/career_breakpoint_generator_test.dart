import 'package:football_data/football_data.dart';
import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  final generator = CareerBreakpointGenerator(MockFootballDataProvider());

  test('generates a question with a non-negative correct value', () async {
    final question = await generator.generate(const MatchSeed(1));
    expect(question.correctValue, greaterThanOrEqualTo(0));
  });

  test('the same seed generates the same question', () async {
    final a = await generator.generate(const MatchSeed(55));
    final b = await generator.generate(const MatchSeed(55));
    expect(a, b);
  });

  test(
    'correct value matches the underlying stat for the chosen type',
    () async {
      final footballData = MockFootballDataProvider();
      final question = await generator.generate(const MatchSeed(7));
      final stats = (await footballData.getPlayerStatistics(
        PlayerStatisticsQuery(playerId: question.player.internalId),
      )).first;

      final expected = switch (question.statType) {
        CareerStatType.appearances => stats.appearances,
        CareerStatType.goals => stats.goals,
        CareerStatType.assists => stats.assists,
      };
      expect(question.correctValue, expected);
    },
  );

  test(
    'ClosestEstimateScoringStrategy scores an exact guess as correct',
    () async {
      final question = await generator.generate(const MatchSeed(9));
      const strategy = ClosestEstimateScoringStrategy();
      final result = strategy.score(
        answer: question.correctValue,
        expected: question.correctValue,
        elapsed: Duration.zero,
        timeLimit: const Duration(seconds: 30),
      );
      expect(result.isCorrect, isTrue);
      expect(result.points, result.maxPoints);
    },
  );
}
