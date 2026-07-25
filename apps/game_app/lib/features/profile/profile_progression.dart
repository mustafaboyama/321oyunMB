/// Presentational-only "Level"/"Rank tier" derivation from a rating
/// value, used by the home header's compact profile card. Driven by
/// Ranked Elo (`rankedEloProvider`, from `leaderboard_domain`'s
/// `MatchSettlementRepository`, default baseline 1000) — Ranked Elo is
/// the ongoing, actually-updated competitive rating once matches are
/// played, unlike `Profile.generalRating`, which nothing ever writes to
/// after profile creation and would otherwise show a permanently-stale
/// number here.
///
/// Neither of these is a new persisted domain concept: this is a small,
/// deterministic, purely client-side function of a rating value the
/// domain already stores — the exact same category as `Profile.winRate`,
/// which is already a derived getter rather than a stored field. If/when
/// a real leveling or ranking system is designed, replace this file's
/// formula, not its call sites.
library;

import 'package:localization/localization.dart';

/// One level per 100 rating points above the 1000 baseline, floored at
/// level 1. Deliberately simple and easy to tune in one place.
int levelForRating(int rating) {
  final aboveBaseline = rating - 1000;
  if (aboveBaseline <= 0) return 1;
  return 1 + (aboveBaseline ~/ 100);
}

/// A coarse rating-tier label ("Bronze"/"Silver"/...) — a common,
/// easy-to-read stand-in for a numeric leaderboard rank, since no real
/// per-user rank is computable yet (see this file's doc comment).
String rankTierForRating(AppLocalizations l10n, int rating) {
  if (rating >= 2000) return l10n.rankTierDiamond;
  if (rating >= 1600) return l10n.rankTierPlatinum;
  if (rating >= 1300) return l10n.rankTierGold;
  if (rating >= 1100) return l10n.rankTierSilver;
  return l10n.rankTierBronze;
}
