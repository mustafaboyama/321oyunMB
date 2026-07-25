import 'package:leaderboard_domain/leaderboard_domain.dart';

/// Carried via `GoRouterState.extra` when navigating to `/matches/lobby`
/// — the target game's [gameId]/[targetRoute] (the existing, unmodified
/// single-player screen's own route), the selected [mode], and the
/// [matchId] to settle under. [matchId] is the same id already used as
/// the energy-spend `requestId` in `DailyGameSection._play()` — reusing
/// one id for both ties the whole attempt together and lets a refund
/// (energy) and a cancellation (match settlement) key off the same
/// value.
final class MatchLobbyArgs {
  const MatchLobbyArgs({
    required this.gameId,
    required this.targetRoute,
    required this.mode,
    required this.matchId,
  });

  final String gameId;
  final String targetRoute;
  final MatchMode mode;
  final String matchId;
}
