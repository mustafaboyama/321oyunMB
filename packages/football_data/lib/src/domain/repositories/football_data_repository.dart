import '../entities/football_competition.dart';
import '../entities/football_player.dart';
import '../entities/football_team.dart';
import '../entities/queries.dart';

/// Provider-independent football data contract (spec §25). The only
/// implementation today is [MockFootballDataProvider], backed by
/// fictional local seed data — see `docs/football-data.md`. No licensed
/// provider (Opta, API-Football, Sportmonks, ...) has been selected.
abstract interface class FootballDataRepository {
  Future<List<FootballPlayer>> getPlayers(PlayerQuery query);

  Future<List<FootballTeam>> getTeams(TeamQuery query);

  Future<List<PlayerCareerEntry>> getPlayerCareer(String internalPlayerId);

  Future<List<PlayerStatistics>> getPlayerStatistics(
    PlayerStatisticsQuery query,
  );

  Future<List<FootballCompetition>> getCompetitions();

  Future<List<FootballSeason>> getSeasons(String competitionId);
}
