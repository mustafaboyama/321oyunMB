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
    final eligiblePlayers = <FootballPlayer>[];
    final careerByPlayer = <String, List<PlayerCareerEntry>>{};

    for (final player in players) {
      final career = await _footballData.getPlayerCareer(player.internalId);
      if (career.length >= minCareerEntriesForTransferDetective) {
        eligiblePlayers.add(player);
        careerByPlayer[player.internalId] = career;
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
