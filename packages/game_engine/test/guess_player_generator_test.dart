import 'package:football_data/football_data.dart';
import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  final generator = GuessPlayerGenerator(MockFootballDataProvider());

  test(
    'generates a question with at least 2 chronological career stops',
    () async {
      final question = await generator.generate(const MatchSeed(1));
      expect(
        question.careerRoute.length,
        greaterThanOrEqualTo(minCareerEntriesForGuessPlayer),
      );
      for (var i = 1; i < question.careerRoute.length; i++) {
        expect(
          question.careerRoute[i].startYear,
          greaterThanOrEqualTo(question.careerRoute[i - 1].startYear),
        );
      }
    },
  );

  test(
    'the chosen player is recognizable and has a known birth year',
    () async {
      for (final seedValue in [1, 2, 3, 42, 999]) {
        final question = await generator.generate(MatchSeed(seedValue));
        expect(
          question.player.recognizability,
          greaterThanOrEqualTo(minRecognizabilityForGuessPlayer),
        );
        expect(question.player.dateOfBirth, isNotNull);
      }
    },
  );

  test('every team referenced in the career route is resolvable', () async {
    final question = await generator.generate(const MatchSeed(5));
    for (final entry in question.careerRoute) {
      expect(question.teamsById.containsKey(entry.teamId), isTrue);
    }
  });

  test('the same seed generates the same question', () async {
    final a = await generator.generate(const MatchSeed(123));
    final b = await generator.generate(const MatchSeed(123));
    expect(a.player.internalId, b.player.internalId);
  });

  test('the chosen player only ever comes from the real (Wikidata) pool, '
      'never the fictional seed data', () async {
    for (final seedValue in [1, 2, 3, 4, 5, 6, 7, 8]) {
      final question = await generator.generate(MatchSeed(seedValue));
      expect(
        question.player.source.externalMappings.any(
          (mapping) => mapping.providerName == 'wikidata',
        ),
        isTrue,
        reason:
            '${question.player.fullName} should be a real, not '
            'fictional, player',
      );
    }
  });
}
