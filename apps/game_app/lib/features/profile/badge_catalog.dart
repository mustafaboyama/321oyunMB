import 'package:localization/localization.dart';

/// Localized display text for a badge id — same pattern as
/// `game_catalog.dart`'s `gameCatalogTitle`: the catalog entity
/// (`achievement_domain`'s `Badge`) only carries an id/rarity/category,
/// display text is resolved here so it's never duplicated per-widget.
String badgeCatalogName(AppLocalizations l10n, String badgeId) =>
    switch (badgeId) {
      'player_1_year' => l10n.badgeOneYearPlayer,
      'player_5_years' => l10n.badgeFiveYearPlayer,
      'win_streak_20' => l10n.badgeWinStreak20,
      'matches_100' => l10n.badgeMatches100,
      'first_tournament' => l10n.badgeFirstTournament,
      'goal_expert' => l10n.badgeGoalExpert,
      _ => badgeId,
    };
