/// How a practice game (transfer_detective, one_club_players,
/// career_breakpoint, team_intersection, guess_player, missing_club) was
/// launched — chosen once, at the catalogue's mode-picker sheet, before any
/// navigation happens (see `game_catalogue_screen.dart`).
///
/// `online` is a valid picker choice but never appears in [PracticeGameArgs]
/// — choosing it routes to `/matches/lobby` (the existing Ranked/Unranked
/// match flow) instead of the game's own route, so the game screen itself
/// only ever needs to distinguish [single] from [hotSeat].
enum PracticeMode { single, hotSeat, online }

/// Carried via `GoRouterState.extra` into a practice game's route. `null`
/// (no extra at all) means [PracticeMode.single] — today's existing,
/// unchanged endless-practice behavior.
final class PracticeGameArgs {
  const PracticeGameArgs({required this.mode});

  final PracticeMode mode;
}
