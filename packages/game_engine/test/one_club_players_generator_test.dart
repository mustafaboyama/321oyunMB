import 'package:football_data/football_data.dart';
import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  final generator = OneClubPlayersGenerator(MockFootballDataProvider());

  test('generates a question with a boolean correct answer', () async {
    final question = await generator.generate(const MatchSeed(1));
    expect(question.correctAnswer, isA<bool>());
  });

  test('the same seed generates the same question', () async {
    final a = await generator.generate(const MatchSeed(10));
    final b = await generator.generate(const MatchSeed(10));
    expect(a, b);
  });

  test('one-club players are correctly identified as such', () async {
    // player-4 (Marco Rossi) in the seed data plays only for team-5 then
    // team-3 as senior clubs — NOT one-club. player-1 has 3 senior clubs.
    // Instead, verify the derivation logic directly through repeated
    // sampling: every generated answer must be internally consistent with
    // the player's own career data.
    final footballData = MockFootballDataProvider();
    for (var seed = 0; seed < 20; seed++) {
      final question = await generator.generate(MatchSeed(seed));
      final career = await footballData.getPlayerCareer(
        question.player.internalId,
      );
      final seniorTeamIds = career
          .where((e) => !e.isYouth && !e.isNationalTeam)
          .map((e) => e.teamId)
          .toSet();

      if (question.promptType == OneClubPromptType.entireCareerAtOneClub) {
        expect(question.correctAnswer, seniorTeamIds.length <= 1);
      }
    }
  });
}
