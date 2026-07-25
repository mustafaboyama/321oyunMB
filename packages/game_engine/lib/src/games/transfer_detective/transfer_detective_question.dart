import 'package:equatable/equatable.dart';
import 'package:football_data/football_data.dart';

/// Show a player's career teams in shuffled order; the user places them
/// back into chronological order. [shuffledTeamIds] is what the UI
/// renders; [correctTeamIdOrder] is [shuffledTeamIds] re-sorted by
/// [PlayerCareerEntry.startYear] and is never shown to the player before
/// they answer.
final class TransferDetectiveQuestion extends Equatable {
  const TransferDetectiveQuestion({
    required this.player,
    required this.careerEntries,
    required this.shuffledTeamIds,
    required this.correctTeamIdOrder,
  });

  final FootballPlayer player;
  final List<PlayerCareerEntry> careerEntries;
  final List<String> shuffledTeamIds;
  final List<String> correctTeamIdOrder;

  @override
  List<Object?> get props => [
    player,
    careerEntries,
    shuffledTeamIds,
    correctTeamIdOrder,
  ];
}
