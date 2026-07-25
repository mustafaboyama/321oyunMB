import 'package:flutter/material.dart';
import 'package:localization/localization.dart';

/// The full game catalogue as data (spec §26/§42): 6 playable now
/// (transfer_detective, one_club_players, career_breakpoint,
/// team_intersection, guess_player, missing_club — see
/// `docs/daily-game.md` for the latter 3), 4 contract-only previews
/// (career_route, know_the_value, market_turbulence, formation_master).
/// Adding a game here is the only change needed to make it appear in the
/// catalogue/home sections.
final class GameCatalogEntry {
  const GameCatalogEntry({
    required this.id,
    required this.icon,
    required this.isPlayable,
    required this.route,
    required this.dailyRotationOrder,
    this.duration,
  });

  final String id;
  final IconData icon;
  final bool isPlayable;
  final String route;

  /// A rough "how long does one round take" hint for the games grid's
  /// duration chip (spec §7) — `null` for an untimed game (`guess_player`)
  /// or a not-yet-playable preview entry. Intentionally a plain literal
  /// here, not imported from each game's own `xyzTimeLimit` controller
  /// constant — this catalog file is data, not presentation, and
  /// shouldn't pull in 5 controllers' worth of Riverpod/game_engine
  /// imports just to read one constant each; the value is documented
  /// per-entry below as mirroring that constant, so a future change to
  /// one must intentionally update the other.
  final Duration? duration;

  /// This game's position in the Günün Oyunu automatic rotation among
  /// *active* (`isPlayable`) games — explicit and manageable rather than
  /// relying on this list's declaration order or (for a future
  /// DB-backed catalogue) whatever order a query happens to return rows
  /// in (spec: "Sıralama stabil olmalı. Veri tabanının rastgele
  /// döndürdüğü sıraya güvenme"). Not required to be contiguous; the
  /// rotation only uses it to *sort* the active subset, never as a raw
  /// array index.
  final int dailyRotationOrder;
}

const List<GameCatalogEntry> gameCatalog = [
  GameCatalogEntry(
    id: 'transfer_detective',
    icon: Icons.travel_explore_outlined,
    isPlayable: true,
    route: '/games/transfer-detective',
    dailyRotationOrder: 0,
    // Mirrors transferDetectiveTimeLimit (transfer_detective_controller.dart).
    duration: Duration(seconds: 30),
  ),
  GameCatalogEntry(
    id: 'one_club_players',
    icon: Icons.flash_on_outlined,
    isPlayable: true,
    route: '/games/one-club-players',
    dailyRotationOrder: 1,
    // Mirrors oneClubPlayersTimeLimit (one_club_players_controller.dart).
    duration: Duration(seconds: 3),
  ),
  GameCatalogEntry(
    id: 'career_breakpoint',
    icon: Icons.query_stats_outlined,
    isPlayable: true,
    route: '/games/career-breakpoint',
    dailyRotationOrder: 2,
    // Mirrors careerBreakpointTimeLimit (career_breakpoint_controller.dart).
    duration: Duration(seconds: 30),
  ),
  GameCatalogEntry(
    id: 'career_route',
    icon: Icons.alt_route_outlined,
    isPlayable: false,
    route: '/games/career-route',
    dailyRotationOrder: 3,
  ),
  GameCatalogEntry(
    id: 'know_the_value',
    icon: Icons.attach_money_outlined,
    isPlayable: false,
    route: '/games/know-the-value',
    dailyRotationOrder: 4,
  ),
  GameCatalogEntry(
    id: 'market_turbulence',
    icon: Icons.show_chart_outlined,
    isPlayable: false,
    route: '/games/market-turbulence',
    dailyRotationOrder: 5,
  ),
  GameCatalogEntry(
    id: 'formation_master',
    icon: Icons.grid_view_outlined,
    isPlayable: false,
    route: '/games/formation-master',
    dailyRotationOrder: 6,
  ),
  GameCatalogEntry(
    id: 'team_intersection',
    icon: Icons.hub_outlined,
    isPlayable: true,
    route: '/games/team-intersection',
    dailyRotationOrder: 7,
    // Mirrors teamIntersectionTimeLimit (team_intersection_controller.dart).
    duration: Duration(seconds: 60),
  ),
  GameCatalogEntry(
    id: 'guess_player',
    icon: Icons.emoji_people_outlined,
    isPlayable: true,
    route: '/games/guess-player',
    dailyRotationOrder: 8,
    // Untimed/clue-driven — no duration constant exists for this game.
  ),
  GameCatalogEntry(
    id: 'missing_club',
    icon: Icons.help_center_outlined,
    isPlayable: true,
    route: '/games/missing-club',
    dailyRotationOrder: 9,
    // Mirrors missingClubTimeLimit (missing_club_controller.dart).
    duration: Duration(seconds: 20),
  ),
];

/// Active games (spec: only `isPlayable` games rotate — "Pasif, silinmiş
/// veya erişime kapalı oyunlar rotasyona dahil edilmesin"), sorted by
/// [GameCatalogEntry.dailyRotationOrder] rather than list-declaration
/// order.
List<GameCatalogEntry> get activeGamesInDailyRotationOrder =>
    gameCatalog.where((g) => g.isPlayable).toList()
      ..sort((a, b) => a.dailyRotationOrder.compareTo(b.dailyRotationOrder));

String gameCatalogTitle(AppLocalizations l10n, String id) => switch (id) {
  'transfer_detective' => l10n.gameTransferDetectiveTitle,
  'one_club_players' => l10n.gameOneClubPlayersTitle,
  'career_breakpoint' => l10n.gameCareerBreakpointTitle,
  'career_route' => l10n.gameCareerRouteTitle,
  'know_the_value' => l10n.gameKnowTheValueTitle,
  'market_turbulence' => l10n.gameMarketTurbulenceTitle,
  'formation_master' => l10n.gameFormationMasterTitle,
  'team_intersection' => l10n.gameTeamIntersectionTitle,
  'guess_player' => l10n.gameGuessPlayerTitle,
  'missing_club' => l10n.gameMissingClubTitle,
  _ => id,
};

String gameCatalogDescription(AppLocalizations l10n, String id) => switch (id) {
  'transfer_detective' => l10n.gameTransferDetectiveDescription,
  'one_club_players' => l10n.gameOneClubPlayersDescription,
  'career_breakpoint' => l10n.gameCareerBreakpointDescription,
  'career_route' => l10n.gameCareerRouteDescription,
  'know_the_value' => l10n.gameKnowTheValueDescription,
  'market_turbulence' => l10n.gameMarketTurbulenceDescription,
  'formation_master' => l10n.gameFormationMasterDescription,
  'team_intersection' => l10n.gameTeamIntersectionDescription,
  'guess_player' => l10n.gameGuessPlayerDescription,
  'missing_club' => l10n.gameMissingClubDescription,
  _ => '',
};
