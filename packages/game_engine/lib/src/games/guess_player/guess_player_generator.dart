import 'package:football_data/football_data.dart';

import '../../engine/match_seed.dart';
import '../../engine/real_data_filter.dart';
import 'guess_player_question.dart';

/// Recognizable enough to be a fair guessing target — mirrors the
/// reference implementation's own gate (independently tunable from Team
/// Intersection's identical-by-coincidence threshold, not shared with it).
const int minRecognizabilityForGuessPlayer = 4;

/// A player needs at least this many career stops for the "one club" and
/// "full route" clues to actually be informative — mirrors the reference
/// implementation's own `careerEntries.length >= 2` gate.
const int minCareerEntriesForGuessPlayer = 2;

final class GuessPlayerGenerator {
  const GuessPlayerGenerator(this._footballData);

  final FootballDataRepository _footballData;

  /// Throws [StateError] if no eligible player exists — same "empty
  /// result set means a data problem" contract as the other generators
  /// in this package.
  Future<GuessPlayerQuestion> generate(MatchSeed seed) async {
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
      if (players[i].recognizability >= minRecognizabilityForGuessPlayer &&
          players[i].dateOfBirth != null &&
          careers[i].length >= minCareerEntriesForGuessPlayer) {
        eligibleIndexes.add(i);
      }
    }
    if (eligibleIndexes.isEmpty) {
      throw StateError(
        'No eligible players to generate a Guess the Player question',
      );
    }

    final index = pickWithSeed(eligibleIndexes, seed);
    final careerRoute = List.of(careers[index])
      ..sort((a, b) => a.startYear.compareTo(b.startYear));

    final allTeamsRaw = await _footballData.getTeams(const TeamQuery());
    final routeTeamIds = careerRoute.map((entry) => entry.teamId).toSet();
    final teamsById = {
      for (final team in allTeamsRaw)
        if (routeTeamIds.contains(team.internalId)) team.internalId: team,
    };

    return GuessPlayerQuestion(
      player: players[index],
      careerRoute: careerRoute,
      teamsById: teamsById,
    );
  }
}
