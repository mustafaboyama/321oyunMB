import 'package:equatable/equatable.dart';
import 'package:football_data/football_data.dart';

/// A player to guess from progressively-revealed clues (spec-inspired
/// "Kim Bu Futbolcu?" mechanic — see `docs/daily-game.md`'s sibling games
/// doc). The 5 clue *texts* (nationality, position, birth year, one club,
/// full route) are derived from [player]/[careerRoute] by the caller (the
/// same "derive display text from data, don't store it redundantly"
/// pattern `one_club_players_screen.dart`'s `_promptText` already uses) —
/// this question only carries the underlying facts.
final class GuessPlayerQuestion extends Equatable {
  const GuessPlayerQuestion({
    required this.player,
    required this.careerRoute,
    required this.teamsById,
  });

  final FootballPlayer player;

  /// Chronological, at least 2 entries — guaranteed by the generator's
  /// eligibility gate.
  final List<PlayerCareerEntry> careerRoute;

  /// Every [FootballTeam] referenced by [careerRoute], keyed by id, so a
  /// clue can render a club's real name instead of its internal id.
  final Map<String, FootballTeam> teamsById;

  @override
  List<Object?> get props => [player, careerRoute, teamsById];
}
