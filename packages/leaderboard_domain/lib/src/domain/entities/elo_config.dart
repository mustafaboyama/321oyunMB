import 'package:equatable/equatable.dart';

/// One margin bucket: a match whose relative score margin is at most
/// [maxRelativeMargin] uses [multiplier]. Across an [EloConfig]'s
/// [EloConfig.marginTiers], values must be ascending, and the last tier
/// should cover up to `1.0` (the maximum a clamped relative margin can
/// ever be) so every match resolves to a defined multiplier.
final class MarginTier extends Equatable {
  const MarginTier({required this.maxRelativeMargin, required this.multiplier});

  final double maxRelativeMargin;
  final double multiplier;

  @override
  List<Object?> get props => [maxRelativeMargin, multiplier];
}

/// Tunable knobs for Elo settlement — never hardcode a K-factor or a
/// margin multiplier inline in a widget/service; always read it from
/// here (spec: "Bu değerleri componentte hardcode etmek yerine Elo
/// config içinde tut").
///
/// Default margin tiers adapt the product spec's illustrative "3-0 beats
/// 3-1 beats 3-2" example — which does not literally apply here, since
/// this app's mini-games each produce a single numeric point score, not
/// a best-of-N scoreline — into a relative-score-margin bucketing (see
/// [relativeMargin]): a margin of at most a third of the winner's score
/// is the baseline multiplier, up to two-thirds is a moderate bump, and
/// anything beyond that is the capped maximum — so a big win earns more
/// than a narrow one, bounded, never unlimited.
final class EloConfig extends Equatable {
  const EloConfig({
    this.rankedKFactor = 32,
    this.tournamentKFactor = 32,
    this.marginTiers = const [
      MarginTier(maxRelativeMargin: 0.34, multiplier: 1.00),
      MarginTier(maxRelativeMargin: 0.67, multiplier: 1.15),
      MarginTier(maxRelativeMargin: 1.00, multiplier: 1.30),
    ],
  });

  final int rankedKFactor;
  final int tournamentKFactor;

  /// Ascending by [MarginTier.maxRelativeMargin]; the last tier must
  /// cover up to `1.0` since [marginMultiplierFor]'s input is always
  /// clamped to that range.
  final List<MarginTier> marginTiers;

  /// Maps a relative score margin (already clamped to `[0,1]` — see
  /// [relativeMargin]) to a multiplier, by the first tier whose
  /// [MarginTier.maxRelativeMargin] is at least the margin.
  double marginMultiplierFor(double relativeMargin) {
    for (final tier in marginTiers) {
      if (relativeMargin <= tier.maxRelativeMargin) return tier.multiplier;
    }
    return marginTiers.isEmpty ? 1.0 : marginTiers.last.multiplier;
  }

  @override
  List<Object?> get props => [rankedKFactor, tournamentKFactor, marginTiers];
}

/// Score margin between a winner and a loser, relative to the winner's
/// score, clamped to `[0,1]` — the input [EloConfig.marginMultiplierFor]
/// buckets on. A non-positive [winnerScore] (a 0-0 or degenerate result)
/// is defined as zero margin rather than dividing by zero.
double relativeMargin({required int winnerScore, required int loserScore}) {
  if (winnerScore <= 0) return 0;
  final margin = (winnerScore - loserScore) / winnerScore;
  return margin.clamp(0.0, 1.0);
}
