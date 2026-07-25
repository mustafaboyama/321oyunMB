import 'dart:math';

/// DEVELOPMENT-ONLY stand-in for a real second player's score. Needed
/// because the only `RealtimeGameRepository` implementation today
/// (`LocalTwoPlayerSimulatorRealtimeGameRepository`) is a bot simulator
/// whose own per-question coin-flip API doesn't map onto this app's
/// varied per-game point-scoring formulas — see `docs/matches-and-rating.md`
/// for the full reasoning. Deterministic per [seed] (the room's own
/// `MatchSeed.value`, so the same room always produces the same
/// "opponent" score), scaled to a plausible fraction of
/// [maxPlausiblePoints] so a match against the bot is winnable but never
/// guaranteed either way.
int syntheticOpponentScore({
  required int seed,
  required int maxPlausiblePoints,
}) {
  if (maxPlausiblePoints <= 0) return 0;
  final random = Random(seed);
  // Centered around ~55% of the max, +/-30 percentage points — a
  // competitive spread without being a guaranteed win or loss.
  final fraction = (0.55 + (random.nextDouble() - 0.5) * 0.6).clamp(0.0, 1.0);
  return (maxPlausiblePoints * fraction).round();
}
