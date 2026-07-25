import 'package:football_data/football_data.dart';
import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

/// A single-player fixture repository — lets a test control exactly what
/// career data the generator sees, independent of the real seed pool's
/// size or content.
final class _FixedRepository implements FootballDataRepository {
  _FixedRepository({required this.players, required this.careers});

  final List<FootballPlayer> players;
  final Map<String, List<PlayerCareerEntry>> careers;

  @override
  Future<List<FootballPlayer>> getPlayers(PlayerQuery query) async => players;

  @override
  Future<List<PlayerCareerEntry>> getPlayerCareer(
    String internalPlayerId,
  ) async => careers[internalPlayerId] ?? const [];

  @override
  Future<List<FootballTeam>> getTeams(TeamQuery query) async => const [];

  @override
  Future<List<PlayerStatistics>> getPlayerStatistics(
    PlayerStatisticsQuery query,
  ) async => const [];

  @override
  Future<List<FootballCompetition>> getCompetitions() async => const [];

  @override
  Future<List<FootballSeason>> getSeasons(String competitionId) async =>
      const [];
}

final _source = SourceMetadata(
  lastUpdated: DateTime(2026),
  dataVersion: 'test',
);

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

  test('a player who rejoined the same club (a repeated teamId in their '
      'career, e.g. two separate stints) is excluded — the UI keys each '
      'shown club by its team ID, so a repeated club would collide, and '
      '"put these clubs in order" is not well-posed if one club would need '
      'to appear at two positions', () async {
    final rejoiningPlayer = FootballPlayer(
      internalId: 'rejoiner',
      fullName: 'Rejoining Player',
      nationalityCountryCode: 'ZZ',
      position: 'Forward',
      recognizability: 3,
      source: _source,
    );
    final onlyEligiblePlayer = FootballPlayer(
      internalId: 'clean',
      fullName: 'Clean Career Player',
      nationalityCountryCode: 'ZZ',
      position: 'Forward',
      recognizability: 3,
      source: _source,
    );
    final repository = _FixedRepository(
      players: [rejoiningPlayer, onlyEligiblePlayer],
      careers: {
        'rejoiner': const [
          PlayerCareerEntry(
            playerId: 'rejoiner',
            teamId: 'team-a',
            startYear: 2010,
            endYear: 2012,
          ),
          PlayerCareerEntry(
            playerId: 'rejoiner',
            teamId: 'team-b',
            startYear: 2012,
            endYear: 2015,
          ),
          // Rejoins team-a — a repeated teamId.
          PlayerCareerEntry(
            playerId: 'rejoiner',
            teamId: 'team-a',
            startYear: 2015,
            endYear: 2018,
          ),
        ],
        'clean': const [
          PlayerCareerEntry(
            playerId: 'clean',
            teamId: 'team-c',
            startYear: 2010,
            endYear: 2012,
          ),
          PlayerCareerEntry(
            playerId: 'clean',
            teamId: 'team-d',
            startYear: 2012,
            endYear: 2015,
          ),
          PlayerCareerEntry(
            playerId: 'clean',
            teamId: 'team-e',
            startYear: 2015,
            endYear: 2018,
          ),
        ],
      },
    );
    final fixtureGenerator = TransferDetectiveGenerator(repository);

    // Every seed must resolve to the one eligible player, never the
    // rejoining one — proves exclusion, not just "usually excluded".
    for (final seedValue in [1, 2, 3, 4, 5, 100, 999]) {
      final question = await fixtureGenerator.generate(MatchSeed(seedValue));
      expect(question.player.internalId, 'clean');
    }
  });
}
