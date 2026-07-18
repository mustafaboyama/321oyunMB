import 'package:flutter/material.dart';
import 'package:localization/localization.dart';

/// The full game catalogue as data (spec §26/§42): 3 playable now, 4
/// contract-only previews. Adding a game here is the only change needed
/// to make it appear in the catalogue/home sections.
final class GameCatalogEntry {
  const GameCatalogEntry({
    required this.id,
    required this.icon,
    required this.isPlayable,
    required this.route,
  });

  final String id;
  final IconData icon;
  final bool isPlayable;
  final String route;
}

const List<GameCatalogEntry> gameCatalog = [
  GameCatalogEntry(
    id: 'transfer_detective',
    icon: Icons.travel_explore_outlined,
    isPlayable: true,
    route: '/games/transfer-detective',
  ),
  GameCatalogEntry(
    id: 'one_club_players',
    icon: Icons.flash_on_outlined,
    isPlayable: true,
    route: '/games/one-club-players',
  ),
  GameCatalogEntry(
    id: 'career_breakpoint',
    icon: Icons.query_stats_outlined,
    isPlayable: true,
    route: '/games/career-breakpoint',
  ),
  GameCatalogEntry(
    id: 'career_route',
    icon: Icons.alt_route_outlined,
    isPlayable: false,
    route: '/games/career-route',
  ),
  GameCatalogEntry(
    id: 'know_the_value',
    icon: Icons.attach_money_outlined,
    isPlayable: false,
    route: '/games/know-the-value',
  ),
  GameCatalogEntry(
    id: 'market_turbulence',
    icon: Icons.show_chart_outlined,
    isPlayable: false,
    route: '/games/market-turbulence',
  ),
  GameCatalogEntry(
    id: 'formation_master',
    icon: Icons.grid_view_outlined,
    isPlayable: false,
    route: '/games/formation-master',
  ),
];

String gameCatalogTitle(AppLocalizations l10n, String id) => switch (id) {
  'transfer_detective' => l10n.gameTransferDetectiveTitle,
  'one_club_players' => l10n.gameOneClubPlayersTitle,
  'career_breakpoint' => l10n.gameCareerBreakpointTitle,
  'career_route' => l10n.gameCareerRouteTitle,
  'know_the_value' => l10n.gameKnowTheValueTitle,
  'market_turbulence' => l10n.gameMarketTurbulenceTitle,
  'formation_master' => l10n.gameFormationMasterTitle,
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
  _ => '',
};
