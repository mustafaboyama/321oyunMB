import 'package:equatable/equatable.dart';
import 'package:football_data/football_data.dart';

/// Five clubs shown to the player, who must name a footballer that
/// played for as many of them as possible (spec-inspired "Takım
/// Kesişimi" mechanic — see `docs/daily-game.md`'s sibling games doc).
/// [bestAnswerPlayerId]/[bestMatchCount] are the objectively best answer
/// among every player in the pool, computed once at generation time
/// purely for reference/reveal — the actual scoring for a submitted
/// guess is computed fresh from that player's own career data (see
/// `TeamIntersectionScoringStrategy`), never read off this question.
final class TeamIntersectionQuestion extends Equatable {
  const TeamIntersectionQuestion({
    required this.teams,
    required this.bestAnswerPlayerId,
    required this.bestAnswerPlayerName,
    required this.bestMatchCount,
  });

  /// Exactly 5 clubs, in the order they should be shown.
  final List<FootballTeam> teams;

  final String bestAnswerPlayerId;
  final String bestAnswerPlayerName;

  /// How many of [teams] the best-known answer played for — always >= 2
  /// (the generator only ever produces questions with a scorable answer).
  final int bestMatchCount;

  @override
  List<Object?> get props => [
    teams,
    bestAnswerPlayerId,
    bestAnswerPlayerName,
    bestMatchCount,
  ];
}
