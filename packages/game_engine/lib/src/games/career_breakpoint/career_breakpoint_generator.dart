import 'package:football_data/football_data.dart';

import '../../engine/match_seed.dart';
import 'career_breakpoint_question.dart';

final class CareerBreakpointGenerator {
  const CareerBreakpointGenerator(this._footballData);

  final FootballDataRepository _footballData;

  Future<CareerBreakpointQuestion> generate(MatchSeed seed) async {
    final players = await _footballData.getPlayers(const PlayerQuery());
    final eligiblePlayers = <FootballPlayer>[];
    final statsByPlayer = <String, PlayerStatistics>{};

    for (final player in players) {
      final stats = await _footballData.getPlayerStatistics(
        PlayerStatisticsQuery(playerId: player.internalId),
      );
      if (stats.isNotEmpty) {
        eligiblePlayers.add(player);
        statsByPlayer[player.internalId] = stats.first;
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
