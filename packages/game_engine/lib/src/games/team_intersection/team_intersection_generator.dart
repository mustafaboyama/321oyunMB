import 'package:football_data/football_data.dart';

import '../../engine/match_seed.dart';
import '../../engine/real_data_filter.dart';
import 'team_intersection_question.dart';

/// Eligibility gate for the *seed* player a question is built around —
/// mirrors the reference implementation's own gate (recognizable enough
/// to be a fair answer, and played for at least 2 distinct clubs so a
/// scorable — `matchCount >= 2` — intersection exists by construction).
const int minRecognizabilityForSeedPlayer = 4;

const int shownTeamCount = 5;

final class TeamIntersectionGenerator {
  const TeamIntersectionGenerator(this._footballData);

  final FootballDataRepository _footballData;

  /// Builds a question on-demand from a live query, not from an
  /// offline-pregenerated rounds file — the real player pool
  /// (~2,450 entries, see `docs/football-data.md`) is small enough that
  /// scanning it in memory once per question is cheap, and this keeps
  /// the same "every question comes from `FootballDataRepository` +
  /// `MatchSeed`" shape every other generator in this package uses.
  ///
  /// Throws [StateError] if no eligible seed player exists — same
  /// "empty result set means a data problem" contract as
  /// [TransferDetectiveGenerator].
  Future<TeamIntersectionQuestion> generate(MatchSeed seed) async {
    // Scoped to the real, Wikidata-sourced pool only (see
    // `docs/football-data.md`) — the small fictional pool (`Riverside
    // United`, etc.) exists solely so `career_breakpoint` has
    // stats-bearing players; mixing an obviously-fake club name in among
    // 5 otherwise-real clubs here would look like a bug, not a feature.
    final allPlayers = await _footballData.getPlayers(const PlayerQuery());
    final players = allPlayers
        .where((player) => isFromRealDataSource(player.source))
        .toList();
    final careers = await Future.wait(
      players.map((player) => _footballData.getPlayerCareer(player.internalId)),
    );
    final careerTeamIdsByIndex = List<Set<String>>.generate(
      players.length,
      (i) => careers[i].map((entry) => entry.teamId).toSet(),
    );

    final eligibleIndexes = <int>[];
    for (var i = 0; i < players.length; i++) {
      if (players[i].recognizability >= minRecognizabilityForSeedPlayer &&
          careerTeamIdsByIndex[i].length >= 2) {
        eligibleIndexes.add(i);
      }
    }
    if (eligibleIndexes.isEmpty) {
      throw StateError(
        'No eligible players to generate a Team Intersection question',
      );
    }

    // `shuffledWithSeed` has no salt parameter (see `match_seed.dart`), so
    // every "pick N without replacement" step below uses salted
    // `pickWithSeed` calls against a shrinking pool instead — each salt
    // value is used exactly once across the whole method so no two picks
    // ever share the same underlying random stream.
    var salt = 0;
    final seedIndex = pickWithSeed(eligibleIndexes, seed, salt: salt++);

    final remainingCore = careerTeamIdsByIndex[seedIndex].toList();
    final coreTeamIds = <String>[];
    while (coreTeamIds.length < shownTeamCount && remainingCore.isNotEmpty) {
      final picked = pickWithSeed(remainingCore, seed, salt: salt++);
      remainingCore.remove(picked);
      coreTeamIds.add(picked);
    }

    final allTeamsRaw = await _footballData.getTeams(const TeamQuery());
    final allTeams = allTeamsRaw
        .where((team) => isFromRealDataSource(team.source))
        .toList();
    final teamsById = {for (final team in allTeams) team.internalId: team};

    final decoyPool = allTeams
        .map((team) => team.internalId)
        .where((id) => !coreTeamIds.contains(id))
        .toList();
    final shownTeamIds = List<String>.of(coreTeamIds);
    while (shownTeamIds.length < shownTeamCount && decoyPool.isNotEmpty) {
      final picked = pickWithSeed(decoyPool, seed, salt: salt++);
      decoyPool.remove(picked);
      shownTeamIds.add(picked);
    }

    final shuffledShownTeamIds = shuffledWithSeed(shownTeamIds, seed);
    final shownTeams = shuffledShownTeamIds
        .map((id) => teamsById[id])
        .whereType<FootballTeam>()
        .toList();

    final shownTeamIdSet = shownTeams.map((team) => team.internalId).toSet();
    var bestIndex = seedIndex;
    var bestMatchCount = careerTeamIdsByIndex[seedIndex]
        .intersection(shownTeamIdSet)
        .length;
    for (var i = 0; i < players.length; i++) {
      final matchCount = careerTeamIdsByIndex[i]
          .intersection(shownTeamIdSet)
          .length;
      if (matchCount > bestMatchCount) {
        bestMatchCount = matchCount;
        bestIndex = i;
      }
    }

    return TeamIntersectionQuestion(
      teams: shownTeams,
      bestAnswerPlayerId: players[bestIndex].internalId,
      bestAnswerPlayerName: players[bestIndex].fullName,
      bestMatchCount: bestMatchCount,
    );
  }
}
