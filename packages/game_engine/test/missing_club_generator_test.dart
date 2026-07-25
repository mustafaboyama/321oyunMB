import 'package:football_data/football_data.dart';
import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  final generator = MissingClubGenerator(MockFootballDataProvider());

  test('redacts an interior stop, never the first or last', () async {
    for (final seedValue in [1, 2, 3, 42, 999]) {
      final question = await generator.generate(MatchSeed(seedValue));
      expect(question.redactedIndex, greaterThan(0));
      expect(question.redactedIndex, lessThan(question.careerRoute.length - 1));
    }
  });

  test('offers exactly 4 options, exactly one of which is correct', () async {
    final question = await generator.generate(const MatchSeed(1));
    expect(question.options, hasLength(missingClubOptionCount));
    expect(
      question.options.where(
        (team) => team.internalId == question.correctTeamId,
      ),
      hasLength(1),
    );
  });

  test('the correct team matches the redacted career-route entry', () async {
    final question = await generator.generate(const MatchSeed(7));
    expect(
      question.careerRoute[question.redactedIndex].teamId,
      question.correctTeamId,
    );
  });

  test('the same seed generates the same question', () async {
    final a = await generator.generate(const MatchSeed(123));
    final b = await generator.generate(const MatchSeed(123));
    expect(a.player.internalId, b.player.internalId);
    expect(a.redactedIndex, b.redactedIndex);
    expect(
      a.options.map((t) => t.internalId),
      b.options.map((t) => t.internalId),
    );
  });

  test(
    'the chosen player only ever comes from the real (Wikidata) pool',
    () async {
      for (final seedValue in [1, 2, 3, 4, 5, 6, 7, 8]) {
        final question = await generator.generate(MatchSeed(seedValue));
        expect(
          question.player.source.externalMappings.any(
            (mapping) => mapping.providerName == 'wikidata',
          ),
          isTrue,
        );
      }
    },
  );

  test('no distractor option duplicates a club already visible in the '
      'route', () async {
    for (final seedValue in [1, 2, 3, 4, 5]) {
      final question = await generator.generate(MatchSeed(seedValue));
      final visibleTeamIds =
          question.careerRoute.map((entry) => entry.teamId).toSet()
            ..remove(question.correctTeamId);
      for (final option in question.options) {
        if (option.internalId == question.correctTeamId) continue;
        expect(visibleTeamIds.contains(option.internalId), isFalse);
      }
    }
  });
}
