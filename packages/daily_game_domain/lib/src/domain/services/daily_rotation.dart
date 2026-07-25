import 'istanbul_calendar.dart';

/// Pure, deterministic "which active game is today's automatic pick"
/// resolver (spec: `activeGames[(daysSinceConfiguredEpoch) % activeGames.length]`).
///
/// No I/O, no randomness, and no reliance on however a database happens
/// to order query results — [activeGameIdsInOrder] must already be
/// filtered to active/reachable games and sorted by a stable order (e.g.
/// each game's `dailyRotationOrder`) *before* being passed in here; this
/// function only does the epoch-day arithmetic.
///
/// Returns `null` if [activeGameIdsInOrder] is empty (no active games to
/// rotate through) — callers must treat that as an empty/unavailable
/// state, never as an exception (spec: "Oyun sayısı değiştiğinde sistem
/// hata vermemeli").
String? resolveAutomaticDailyGameId({
  required List<String> activeGameIdsInOrder,
  required DateTime date,
  required DateTime epoch,
}) {
  if (activeGameIdsInOrder.isEmpty) return null;
  final elapsedDays = daysSinceEpoch(date: date, epoch: epoch);
  final index = elapsedDays % activeGameIdsInOrder.length;
  return activeGameIdsInOrder[index];
}
