import 'package:football_data/football_data.dart';

import '../../engine/match_seed.dart';
import 'career_breakpoint_question.dart';

final class CareerBreakpointGenerator {
  const CareerBreakpointGenerator(this._footballData);

  final FootballDataRepository _footballData;

  Future<CareerBreakpointQuestion> generate(MatchSeed seed) async {
    final players = await _footballData.getPlayers(const PlayerQuery());
    // `Future.wait`, not a sequential `await` per player in a loop — see
    // `transfer_detective_generator.dart`'s identical fix for why this
    // matters now that the real player pool is ~2,450 entries, not 8.
    final statsLists = await Future.wait(
      players.map(
        (player) => _footballData.getPlayerStatistics(
          PlayerStatisticsQuery(playerId: player.internalId),
        ),
      ),
    );

    final eligiblePlayers = <FootballPlayer>[];
    final statsByPlayer = <String, PlayerStatistics>{};
    for (var i = 0; i < players.length; i++) {
      final stats = statsLists[i];
      if (stats.isNotEmpty) {
        eligiblePlayers.add(players[i]);
        statsByPlayer[players[i].internalId] = stats.first;
      }
    }

    if (eligiblePlayers.isEmpty) {
      throw StateError(
        'No players with statistics to generate a Career Breakpoint question',
      );
    }

    final player = pickWithSeed(eligiblePlayers, seed);
    final stats = statsByPlayer[player.internalId]!;
    final statType = pickWithSeed(CareerStatType.values, seed, salt: 2);

    final correctValue = switch (statType) {
      CareerStatType.appearances => stats.appearances,
      CareerStatType.goals => stats.goals,
      CareerStatType.assists => stats.assists,
    };

    return CareerBreakpointQuestion(
      player: player,
      statType: statType,
      correctValue: correctValue,
    );
  }
}
