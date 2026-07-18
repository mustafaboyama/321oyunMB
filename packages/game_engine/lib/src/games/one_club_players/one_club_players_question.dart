import 'package:equatable/equatable.dart';
import 'package:football_data/football_data.dart';

/// A three-second yes/no prompt about a player's career (spec §26).
enum OneClubPromptType { entireCareerAtOneClub, moreThanTenYearsProfessional }

final class OneClubPlayersQuestion extends Equatable {
  const OneClubPlayersQuestion({
    required this.player,
    required this.promptType,
    required this.correctAnswer,
  });

  final FootballPlayer player;
  final OneClubPromptType promptType;
  final bool correctAnswer;

  @override
  List<Object?> get props => [player, promptType, correctAnswer];
}
