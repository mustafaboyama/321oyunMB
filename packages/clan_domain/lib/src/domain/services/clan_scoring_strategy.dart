import '../entities/clan_entities.dart';

/// Provider-independent clan score computation (spec §22: "Do not
/// implement a simple sum of player ELO as the final clan scoring
/// algorithm. Define a configurable clan scoring strategy interface.").
/// No production formula has been decided — see
/// `docs/unresolved-decisions.md`.
abstract interface class ClanScoringStrategy {
  int computeScore({
    required Clan clan,
    required Map<String, int> memberRatings,
  });
}

/// Reference implementation only — the average (not sum) of member
/// ratings, so a single high-rated member can't inflate score
/// disproportionately for a small clan. Not an endorsed production
/// formula.
final class AverageRatingClanScoringStrategy implements ClanScoringStrategy {
  const AverageRatingClanScoringStrategy();

  @override
  int computeScore({
    required Clan clan,
    required Map<String, int> memberRatings,
  }) {
    if (clan.members.isEmpty) return 0;
    final total = clan.members.fold<int>(
      0,
      (sum, m) => sum + (memberRatings[m.userId] ?? 0),
    );
    return total ~/ clan.members.length;
  }
}
