import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_engine/game_engine.dart';

import '../games/career_breakpoint/presentation/controllers/career_breakpoint_controller.dart';
import '../games/guess_player/presentation/controllers/guess_player_controller.dart';
import '../games/missing_club/presentation/controllers/missing_club_controller.dart';
import '../games/one_club_players/presentation/controllers/one_club_players_controller.dart';
import '../games/team_intersection/presentation/controllers/team_intersection_controller.dart';
import '../games/transfer_detective/presentation/controllers/transfer_detective_controller.dart';

/// Lets the match lobby observe a played round's final [ScoreResult]
/// from *outside* that game's own screen/controller, without any of the
/// 6 existing single-player games needing to change at all — every one
/// of them already exposes a `result: ScoreResult?` field on its own
/// `AsyncNotifier` state; this is just a `gameId`-keyed lookup over the
/// providers already registered in `core_providers.dart`. Returns `null`
/// both for "not this gameId" and "no result yet" — the caller cannot
/// (and does not need to) distinguish the two.
ScoreResult? watchGameResult(WidgetRef ref, String gameId) => switch (gameId) {
  'transfer_detective' =>
    ref.watch(transferDetectiveControllerProvider).value?.result,
  'one_club_players' =>
    ref.watch(oneClubPlayersControllerProvider).value?.result,
  'career_breakpoint' =>
    ref.watch(careerBreakpointControllerProvider).value?.result,
  'team_intersection' =>
    ref.watch(teamIntersectionControllerProvider).value?.result,
  'guess_player' => ref.watch(guessPlayerControllerProvider).value?.result,
  'missing_club' => ref.watch(missingClubControllerProvider).value?.result,
  _ => null,
};
