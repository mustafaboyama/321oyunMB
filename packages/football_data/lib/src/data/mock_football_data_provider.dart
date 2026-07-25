import 'dart:convert';

import '../domain/entities/football_competition.dart';
import '../domain/entities/football_player.dart';
import '../domain/entities/football_team.dart';
import '../domain/entities/queries.dart';
import '../domain/entities/source_metadata.dart';
import '../domain/repositories/football_data_repository.dart';
import 'seed_data.dart';

/// DEVELOPMENT-ONLY [FootballDataRepository] backed by local seed data:
/// a small hand-authored fictional pool (the only pool with player
/// statistics — see `seed/fictional_seed_data.dart`) plus a much larger
/// real, Wikidata-sourced pool (see `seed/real_players_seed_data.dart`
/// and `docs/football-data.md`). No licensed football data provider is
/// integrated. Do not use in production.
final class MockFootballDataProvider implements FootballDataRepository {
  MockFootballDataProvider() {
    _source = SourceMetadata(
      lastUpdated: DateTime(2026, 1, 1),
      dataVersion: '1.0.0-mock',
    );

    _teams = [
      ..._parseTeams(teamsSeedJson, source: _source),
      ..._parseTeams(realTeamsSeedJson, source: null),
    ];

    _players = [
      ..._parsePlayers(playersSeedJson, source: _source),
      ..._parsePlayers(realPlayersSeedJson, source: null),
    ];

    _careersByPlayerId = {};
    for (final json in [
      ...(jsonDecode(playerCareersSeedJson) as List<dynamic>)
          .cast<Map<String, dynamic>>(),
      ...(jsonDecode(realCareersSeedJson) as List<dynamic>)
          .cast<Map<String, dynamic>>(),
    ]) {
      final entry = PlayerCareerEntry(
        playerId: json['playerId'] as String,
        teamId: json['teamId'] as String,
        startYear: json['startYear'] as int,
        endYear: json['endYear'] as int?,
        isLoan: json['isLoan'] as bool? ?? false,
        isYouth: json['isYouth'] as bool? ?? false,
        isNationalTeam: json['isNationalTeam'] as bool? ?? false,
      );
      _careersByPlayerId.putIfAbsent(entry.playerId, () => []).add(entry);
    }

    _statisticsByPlayerId = {};
    for (final json
        in (jsonDecode(playerStatisticsSeedJson) as List<dynamic>)
            .cast<Map<String, dynamic>>()) {
      final stat = PlayerStatistics(
        playerId: json['playerId'] as String,
        appearances: json['appearances'] as int,
        goals: json['goals'] as int,
        assists: json['assists'] as int,
      );
      _statisticsByPlayerId.putIfAbsent(stat.playerId, () => []).add(stat);
    }

    _competitions = (jsonDecode(competitionsSeedJson) as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(
          (json) => FootballCompetition(
            internalId: json['internalId'] as String,
            name: json['name'] as String,
            countryCode: json['countryCode'] as String?,
            source: _source,
          ),
        )
        .toList();
  }

  late final SourceMetadata _source;
  late final List<FootballTeam> _teams;
  late final List<FootballPlayer> _players;
  late final Map<String, List<PlayerCareerEntry>> _careersByPlayerId;
  late final Map<String, List<PlayerStatistics>> _statisticsByPlayerId;
  late final List<FootballCompetition> _competitions;

  @override
  Future<List<FootballPlayer>> getPlayers(PlayerQuery query) async {
    return _players.where((player) {
      if (query.nameContains != null &&
          !player.fullName.toLowerCase().contains(
            query.nameContains!.toLowerCase(),
          )) {
        return false;
      }
      if (query.nationalityCountryCode != null &&
          player.nationalityCountryCode != query.nationalityCountryCode) {
        return false;
      }
      if (query.teamId != null) {
        final career = _careersByPlayerId[player.internalId] ?? const [];
        if (!career.any((entry) => entry.teamId == query.teamId)) return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<List<FootballTeam>> getTeams(TeamQuery query) async {
    return _teams.where((team) {
      if (query.nameContains != null &&
          !team.name.toLowerCase().contains(
            query.nameContains!.toLowerCase(),
          )) {
        return false;
      }
      if (query.countryCode != null && team.countryCode != query.countryCode) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<List<PlayerCareerEntry>> getPlayerCareer(
    String internalPlayerId,
  ) async {
    final entries = List.of(
      _careersByPlayerId[internalPlayerId] ?? const <PlayerCareerEntry>[],
    );
    entries.sort((a, b) => a.startYear.compareTo(b.startYear));
    return entries;
  }

  @override
  Future<List<PlayerStatistics>> getPlayerStatistics(
    PlayerStatisticsQuery query,
  ) async {
    final stats = _statisticsByPlayerId[query.playerId] ?? const [];
    return stats.where((stat) {
      if (query.competitionId != null &&
          stat.competitionId != query.competitionId) {
        return false;
      }
      if (query.seasonId != null && stat.seasonId != query.seasonId) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<List<FootballCompetition>> getCompetitions() async =>
      List.of(_competitions);

  @override
  Future<List<FootballSeason>> getSeasons(String competitionId) async {
    // No season-level seed data yet — competitions exist, but per-season
    // records are not modeled until a real provider defines what a
    // "season" needs to carry. Returns an empty, correctly-typed list
    // rather than fabricating seasons.
    return const [];
  }

  /// [source]: pass a fixed [SourceMetadata] for the small fictional pool
  /// (every entry shares the same placeholder provenance); pass `null` for
  /// the real Wikidata pool, where each entry instead gets its own
  /// [SourceMetadata] built from that entry's own `wikidataId` — see
  /// [_realEntitySource].
  static List<FootballTeam> _parseTeams(
    String seedJson, {
    required SourceMetadata? source,
  }) {
    return (jsonDecode(seedJson) as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(
          (json) => FootballTeam(
            internalId: json['internalId'] as String,
            name: json['name'] as String,
            shortName: json['shortName'] as String,
            countryCode: json['countryCode'] as String,
            source: source ?? _realEntitySource(json),
          ),
        )
        .toList();
  }

  static List<FootballPlayer> _parsePlayers(
    String seedJson, {
    required SourceMetadata? source,
  }) {
    return (jsonDecode(seedJson) as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map(
          (json) => FootballPlayer(
            internalId: json['internalId'] as String,
            fullName: json['fullName'] as String,
            nationalityCountryCode: json['nationalityCountryCode'] as String,
            position: json['position'] as String,
            // A minority of the real seed data has no known birth year
            // (see `real_players_seed_data.dart`'s generation notes) —
            // `dateOfBirth` is nullable on `FootballPlayer` precisely for
            // this case, rather than fabricating a date.
            dateOfBirth: json['dateOfBirth'] == null
                ? null
                : DateTime.parse(json['dateOfBirth'] as String),
            recognizability: json['recognizability'] as int,
            source: source ?? _realEntitySource(json),
          ),
        )
        .toList();
  }

  /// One [SourceMetadata] per real entity, carrying its own Wikidata
  /// `ExternalSourceMapping` (spec: `docs/football-data.md` — every entity
  /// carries an internal ID separate from an external mapping list so a
  /// real provider integration later attaches its own IDs without
  /// renaming anything internal-ID-dependent). `unverified` because this
  /// is an unlicensed public-data import, not a verified production feed.
  static SourceMetadata _realEntitySource(Map<String, dynamic> json) {
    return SourceMetadata(
      lastUpdated: DateTime(2026, 1, 1),
      dataVersion: '1.0.0-wikidata-import',
      confidenceNote:
          'Wikidata import via tools/data_import; unverified career '
          'end-dates and no market-value/statistics data.',
      externalMappings: [
        ExternalSourceMapping(
          providerName: 'wikidata',
          externalId: json['wikidataId'] as String,
        ),
      ],
    );
  }
}
