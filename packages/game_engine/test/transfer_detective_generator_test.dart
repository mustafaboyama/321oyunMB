import 'package:football_data/football_data.dart';
import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  final generator = TransferDetectiveGenerator(MockFootballDataProvider());

  test('generates a question with the same items shuffled', () async {
    final question = await generator.generate(const MatchSeed(1));
    expect(
      question.shuffledTeamIds.toSet(),
      question.correctTeamIdOrder.toSet(),
    );
    expect(
      question.shuffledTeamIds.length,
      greaterThanOrEqualTo(minCareerEntriesForTransferDetective),
    );
  });

  test('the correct order is chronological by start year', () async {
    final question = await generator.generate(const MatchSeed(2));
    for (var i = 1; i < question.careerEntries.length; i++) {
      expect(
        question.careerEntries[i].startYear,
        greaterThanOrEqualTo(question.careerEntries[i - 1].startYear),
      );
    }
  });

  test('the same seed generates the same question', () async {
    final a = await generator.generate(const MatchSeed(123));
    final b = await generator.generate(const MatchSeed(123));
    expect(a.player.internalId, b.player.internalId);
    expect(a.shuffledTeamIds, b.shuffledTeamIds);
  });

  test(
    'OrderingScoringStrategy awards full points for the correct order',
    () async {
      final question = await generator.generate(const MatchSeed(4));
      const strategy = OrderingScoringStrategy();
      final result = strategy.score(
        answer: question.correctTeamIdOrder,
        expected: question.correctTeamIdOrder,
        elapsed: Duration.zero,
        timeLimit: const Duration(seconds: 30),
      );
      expect(result.isCorrect, isTrue);
    },
  );
}
