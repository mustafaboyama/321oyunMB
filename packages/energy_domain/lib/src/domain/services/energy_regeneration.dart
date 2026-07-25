import '../entities/energy_state.dart';

/// Advances [state] forward to [now], granting one energy point per
/// whole [EnergyState.regenerationInterval] elapsed since
/// [EnergyState.lastEnergyUpdateAt], capped at [EnergyState.maxEnergy].
/// Pure function — the only way [EnergyState.currentEnergy] should ever
/// move forward in time; there is no background timer anywhere that
/// mutates it directly, which is what makes regeneration correct even
/// after the app was fully closed and reopened hours later.
///
/// [lastEnergyUpdateAt] is advanced by exactly the whole intervals
/// consumed — *not* snapped to [now] — so partial progress toward the
/// next point survives being read multiple times. This is what makes
/// regeneration sequential rather than simultaneous (spec: "2 enerji
/// harcanmışsa ilk enerji 30 dakika sonra, ikincisi 60 dakika sonra
/// gelmeli"): if it were snapped to `now` on every read, a later read
/// could never "remember" the 12 minutes that had already ticked by
/// toward the next point.
///
/// A negative elapsed duration (the device clock moved backward) is a
/// no-op — [state] is returned unchanged. This defends only against a
/// clock moving *backward*; genuine anti-tamper requires a real
/// backend-supplied timestamp, which does not exist in this mock-only
/// app yet (same caveat as `daily_game_domain`'s `istanbulDateOnly`).
EnergyState resolveEnergyState(EnergyState state, DateTime now) {
  if (state.currentEnergy >= state.maxEnergy) return state;

  final elapsed = now.difference(state.lastEnergyUpdateAt);
  if (elapsed.isNegative) return state;

  final intervalMicros = state.regenerationInterval.inMicroseconds;
  if (intervalMicros <= 0) return state;

  final wholeIntervals = elapsed.inMicroseconds ~/ intervalMicros;
  if (wholeIntervals <= 0) return state;

  final capacity = state.maxEnergy - state.currentEnergy;
  final grantedPoints = wholeIntervals < capacity ? wholeIntervals : capacity;
  final newEnergy = state.currentEnergy + grantedPoints;

  final newUpdateAt = state.lastEnergyUpdateAt.add(
    Duration(microseconds: grantedPoints * intervalMicros),
  );
  final nextEnergyAt = newEnergy >= state.maxEnergy
      ? null
      : newUpdateAt.add(state.regenerationInterval);

  return EnergyState(
    userId: state.userId,
    currentEnergy: newEnergy,
    maxEnergy: state.maxEnergy,
    lastEnergyUpdateAt: newUpdateAt,
    nextEnergyAt: nextEnergyAt,
    membershipType: state.membershipType,
    regenerationInterval: state.regenerationInterval,
  );
}
