import 'package:equatable/equatable.dart';
import 'package:football_data/football_data.dart';

/// A player's career route shown with one non-terminal stop redacted —
/// the "Eksik Kulüp" (Missing Club) mechanic, a distinct game from
/// `career_route`'s scaffolded-only "Transfer Chain"/path-finding concept
/// (see `career_route_contract.dart`) — see `docs/daily-game.md`'s
/// sibling games doc. [options] always has exactly 4 entries (1 correct +
/// 3 distractors), already shuffled.
final class MissingClubQuestion extends Equatable {
  const MissingClubQuestion({
    required this.player,
    required this.careerRoute,
    required this.redactedIndex,
    required this.options,
    required this.correctTeamId,
    required this.teamsById,
  });

  final FootballPlayer player;

  /// Chronological — the entry at [redactedIndex] is the one the UI
  /// should hide (its team is only revealed via [options], see below).
  final List<PlayerCareerEntry> careerRoute;

  /// Every [FootballTeam] referenced by [careerRoute] *except* the
  /// redacted entry (that one is only resolvable through [options], so
  /// the UI can't accidentally leak it before an answer is submitted) —
  /// resolves the visible, non-redacted stops' real names.
  final Map<String, FootballTeam> teamsById;

  /// Index into [careerRoute] of the redacted stop — never the first or
  /// last entry (a redacted starting/ending club gives away nothing to
  /// compare against, so only interior stops are redacted).
  final int redactedIndex;

  /// 4 candidate teams for the redacted stop, already shuffled — exactly
  /// one has `internalId == correctTeamId`.
  final List<FootballTeam> options;

  final String correctTeamId;

  @override
  List<Object?> get props => [
    player,
    careerRoute,
    teamsById,
    redactedIndex,
    options,
    correctTeamId,
  ];
}
