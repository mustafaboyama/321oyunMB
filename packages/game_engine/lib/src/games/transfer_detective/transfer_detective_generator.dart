import 'package:football_data/football_data.dart';

import '../../engine/match_seed.dart';
import 'transfer_detective_question.dart';

/// Minimum number of career stops required for a player to make a
/// meaningful ordering question.
const int minCareerEntriesForTransferDetective = 3;

final class TransferDetectiveGenerator {
  const TransferDetectiveGenerator(this._footballData);

  final FootballDataRepository _footballData;

  /// Throws [StateError] if no seed player has enough career history —
  /// callers control question count, so an empty result set here means a
  /// data problem, not a valid "no questions" state.
  Future<TransferDetectiveQuestion> generate(MatchSeed seed) async {
    final players = await _footballData.getPlayers(const PlayerQuery());
    // `Future.wait`, not a sequential `await` per player in a loop — with
    // the real ~2,450-player pool (see `docs/football-data.md`), awaiting
    // one at a time turned this into thousands of sequential microtask
    // hops per question generated, which is needlessly slow for calls
    // that are all independent of each other.
    final careers = await Future.wait(
      players.map((player) => _footballData.getPlayerCareer(player.internalId)),
    );

    final eligiblePlayers = <FootballPlayer>[];
    final careerByPlayer = <String, List<PlayerCareerEntry>>{};
    for (var i = 0; i < players.length; i++) {
      final career = careers[i];
      final distinctTeamIds = career.map((entry) => entry.teamId).toSet();
      // Real career data can include a player rejoining the same club in
      // a later stint (e.g. two separate spells at the same team) — the
      // UI keys each shown club by its team ID, and "put these clubs in
      // order" isn't a well-posed question if the same club would need
      // to appear at two different positions. Requiring every shown stop
      // to be a *distinct* club sidesteps both problems.
      if (career.length >= minCareerEntriesForTransferDetective &&
          distinctTeamIds.length == career.length) {
        eligiblePlayers.add(players[i]);
        careerByPlayer[players[i].internalId] = career;
      }
    }

    if (eligiblePlayers.isEmpty) {
      throw StateError(
        'No players with enough career history to generate a Transfer Detective question',
      );
    }

    final player = pickWithSeed(eligiblePlayers, seed);
    final career = List.of(careerByPlayer[player.internalId]!)
      ..sort((a, b) => a.startYear.compareTo(b.startYear));
    final correctOrder = career.map((entry) => entry.teamId).toList();
    final shuffled = shuffledWithSeed(correctOrder, seed);

    return TransferDetectiveQuestion(
      player: player,
      careerEntries: career,
      shuffledTeamIds: shuffled,
      correctTeamIdOrder: correctOrder,
    );
  }
}
