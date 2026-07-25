/// A read-only reference to `apps/game_app`'s game catalogue
/// (`apps/game_app/lib/features/games/catalogue/game_catalog.dart`), for
/// the Game Configuration screen's game picker. The two apps share no
/// backend or package today, so this list must be kept in sync by hand
/// with the real catalogue's ids and `isPlayable` flags — see
/// `docs/daily-game.md`. A shared catalogue service is the eventual fix
/// (tracked in `docs/unresolved-decisions.md`), not a hardcoded list in
/// either app.
final class GameCatalogReference {
  const GameCatalogReference({
    required this.id,
    required this.label,
    required this.isActive,
  });

  final String id;
  final String label;

  /// Mirrors `GameCatalogEntry.isPlayable` — only active games should be
  /// offered as a manual Günün Oyunu selection.
  final bool isActive;
}

const List<GameCatalogReference> gameCatalogReference = [
  GameCatalogReference(
    id: 'transfer_detective',
    label: 'Transfer Detective',
    isActive: true,
  ),
  GameCatalogReference(
    id: 'one_club_players',
    label: 'One-Club Players',
    isActive: true,
  ),
  GameCatalogReference(
    id: 'career_breakpoint',
    label: 'Career Breakpoint',
    isActive: true,
  ),
  GameCatalogReference(
    id: 'career_route',
    label: 'Career Route',
    isActive: false,
  ),
  GameCatalogReference(
    id: 'know_the_value',
    label: 'Know the Value',
    isActive: false,
  ),
  GameCatalogReference(
    id: 'market_turbulence',
    label: 'Market Turbulence',
    isActive: false,
  ),
  GameCatalogReference(
    id: 'formation_master',
    label: 'Formation Master',
    isActive: false,
  ),
];
