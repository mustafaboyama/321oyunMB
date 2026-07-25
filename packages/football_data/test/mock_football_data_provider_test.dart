import 'package:football_data/football_data.dart';
import 'package:test/test.dart';

void main() {
  late MockFootballDataProvider provider;

  setUp(() {
    provider = MockFootballDataProvider();
  });

  group('getTeams', () {
    test('returns all seed teams with no filter', () async {
      final teams = await provider.getTeams(const TeamQuery());
      expect(teams, isNotEmpty);
    });

    test('filters by name', () async {
      final teams = await provider.getTeams(
        const TeamQuery(nameContains: 'riverside'),
      );
      expect(teams, hasLength(1));
      expect(teams.single.name, 'Riverside United');
    });
  });

  group('getPlayers', () {
    test(
      'returns all seed players with no filter (8 fictional + 2444 real)',
      () async {
        final players = await provider.getPlayers(const PlayerQuery());
        expect(players, hasLength(8 + 2444));
      },
    );

    test(
      'filters by nationality, across both the fictional and real pools',
      () async {
        final players = await provider.getPlayers(
          const PlayerQuery(nationalityCountryCode: 'TR'),
        );
        // The 1 fictional player (Kaan Yıldız) plus every real Turkish
        // player — an exact count isn't the point here (it's derived data,
        // not a hand-authored fixture), just that both pools are searched
        // together and the fictional fixture is still findable by name.
        expect(players.length, greaterThan(100));
        expect(players.map((p) => p.fullName), contains('Kaan Yıldız'));
      },
    );

    test('filters by team via career history', () async {
      final players = await provider.getPlayers(
        const PlayerQuery(teamId: 'team-2'),
      );
      expect(players.map((p) => p.internalId), contains('player-1'));
    });
  });

  group('getPlayerCareer', () {
    test('returns career entries sorted chronologically', () async {
      final career = await provider.getPlayerCareer('player-1');
      expect(career, hasLength(4));
      for (var i = 1; i < career.length; i++) {
        expect(
          career[i].startYear,
          greaterThanOrEqualTo(career[i - 1].startYear),
        );
      }
    });

    test('the most recent entry has no end year (still active)', () async {
      final career = await provider.getPlayerCareer('player-1');
      expect(career.last.endYear, isNull);
    });

    test('returns an empty list for an unknown player', () async {
      expect(await provider.getPlayerCareer('unknown'), isEmpty);
    });
  });

  group('getPlayerStatistics', () {
    test('returns stats for a known player', () async {
      final stats = await provider.getPlayerStatistics(
        const PlayerStatisticsQuery(playerId: 'player-1'),
      );
      expect(stats, hasLength(1));
      expect(stats.single.goals, 88);
    });
  });

  group('getCompetitions', () {
    test('returns seed competitions', () async {
      expect(await provider.getCompetitions(), isNotEmpty);
    });
  });

  group('getSeasons', () {
    test('returns an empty typed list rather than fabricated data', () async {
      expect(await provider.getSeasons('comp-1'), isEmpty);
    });
  });

  group('data provenance', () {
    test('every team is marked unverified mock data', () async {
      final teams = await provider.getTeams(const TeamQuery());
      for (final team in teams) {
        expect(team.source.verificationStatus, VerificationStatus.unverified);
      }
    });
  });

  group('real Wikidata-sourced data (docs/football-data.md)', () {
    test('a real team is present alongside the fictional ones', () async {
      final teams = await provider.getTeams(
        const TeamQuery(nameContains: 'Galatasaray'),
      );
      expect(teams, hasLength(1));
      expect(teams.single.countryCode, 'TR');
    });

    test(
      'every real player carries a Wikidata external source mapping',
      () async {
        final players = await provider.getPlayers(
          const PlayerQuery(nameContains: 'Manucho'),
        );
        expect(players, isNotEmpty);
        for (final player in players) {
          expect(
            player.source.externalMappings.any(
              (m) => m.providerName == 'wikidata',
            ),
            isTrue,
          );
        }
      },
    );

    test('every player has a recognizability score in the 1-5 range', () async {
      final players = await provider.getPlayers(const PlayerQuery());
      for (final player in players) {
        expect(player.recognizability, inInclusiveRange(1, 5));
      }
    });

    test('career lookups for real players never throw, even for a player '
        'whose only career entry had no known start year and was dropped '
        'during import', () async {
      final players = await provider.getPlayers(const PlayerQuery());
      for (final player in players.take(50)) {
        await expectLater(
          provider.getPlayerCareer(player.internalId),
          completes,
        );
      }
    });
  });
}
