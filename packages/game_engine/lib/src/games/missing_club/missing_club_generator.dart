import 'package:football_data/football_data.dart';

import '../../engine/match_seed.dart';
import '../../engine/real_data_filter.dart';
import 'missing_club_question.dart';

/// A route needs at least this many stops for a *non-terminal* one to
/// exist to redact (an interior stop, never the first or last — see
/// `MissingClubQuestion.redactedIndex`'s doc comment).
const int minCareerEntriesForMissingClub = 3;

const int missingClubMaxCareerEntries = 6;

const int missingClubOptionCount = 4;

final class MissingClubGenerator {
  const MissingClubGenerator(this._footballData);

  final FootballDataRepository _footballData;

  /// Throws [StateError] if no eligible player exists — same "empty
  /// result set means a data problem" contract as this package's other
  /// generators.
  Future<MissingClubQuestion> generate(MatchSeed seed) async {
    final allPlayers = await _footballData.getPlayers(const PlayerQuery());
    // Real data only — see `real_data_filter.dart`'s doc comment.
    final players = allPlayers
        .where((player) => isFromRealDataSource(player.source))
        .toList();
    final careers = await Future.wait(
      players.map((player) => _footballData.getPlayerCareer(player.internalId)),
    );

    final eligibleIndexes = <int>[];
    for (var i = 0; i < players.length; i++) {
      final career = careers[i];
      final distinctTeamIds = career.map((entry) => entry.teamId).toSet();
      if (career.length >= minCareerEntriesForMissingClub &&
          career.length <= missingClubMaxCareerEntries &&
          distinctTeamIds.length == career.length) {
        eligibleIndexes.add(i);
      }
    }
    if (eligibleIndexes.isEmpty) {
      throw StateError(
        'No eligible players to generate a Missing Club question',
      );
    }

    var salt = 0;
    final playerIndex = pickWithSeed(eligibleIndexes, seed, salt: salt++);
    final careerRoute = List.of(careers[playerIndex])
      ..sort((a, b) => a.startYear.compareTo(b.startYear));

    // Never the first or last stop — redacting an endpoint leaves nothing
    // on one side to compare the redacted club against.
    final interiorIndexes = [
      for (var i = 1; i < careerRoute.length - 1; i++) i,
    ];
    final redactedIndex = pickWithSeed(interiorIndexes, seed, salt: salt++);
    final correctTeamId = careerRoute[redactedIndex].teamId;

    final allTeamsRaw = await _footballData.getTeams(const TeamQuery());
    final allTeams = allTeamsRaw
        .where((team) => isFromRealDataSource(team.source))
        .toList();
    final teamsById = {for (final team in allTeams) team.internalId: team};

    final visibleTeamIds = careerRoute.map((entry) => entry.teamId).toSet();
    final distractorPool = allTeams
        .map((team) => team.internalId)
        .where((id) => !visibleTeamIds.contains(id))
        .toList();

    final optionIds = <String>[correctTeamId];
    while (optionIds.length < missingClubOptionCount &&
        distractorPool.isNotEmpty) {
      final picked = pickWithSeed(distractorPool, seed, salt: salt++);
      distractorPool.remove(picked);
      optionIds.add(picked);
    }

    final shuffledOptionIds = shuffledWithSeed(optionIds, seed);
    final options = shuffledOptionIds
        .map((id) => teamsById[id])
        .whereType<FootballTeam>()
        .toList();

    // Every *visible* stop's team, excluding the redacted one — that one
    // is only resolvable through [options], so the UI can't accidentally
    // look up and leak the answer before it's submitted.
    final visibleQuestionTeamsById = <String, FootballTeam>{};
    for (var i = 0; i < careerRoute.length; i++) {
      if (i == redactedIndex) continue;
      final team = teamsById[careerRoute[i].teamId];
      if (team != null) visibleQuestionTeamsById[team.internalId] = team;
    }

    return MissingClubQuestion(
      player: players[playerIndex],
      careerRoute: careerRoute,
      redactedIndex: redactedIndex,
      options: options,
      correctTeamId: correctTeamId,
      teamsById: visibleQuestionTeamsById,
    );
  }
}
