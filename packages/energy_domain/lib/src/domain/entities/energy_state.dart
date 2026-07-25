import 'package:equatable/equatable.dart';

/// Standard users see the "watch ad, earn +4 energy" affordance; Gold
/// members never do (spec: the ad option must not be shown to Gold
/// members). No purchase/upgrade flow exists yet for [gold] — every
/// seeded user defaults to [standard]; see `docs/economy.md`.
enum MembershipTier { standard, gold }

/// A user's energy balance plus everything needed to resolve how much of
/// it has regenerated since it was last read — see
/// `energy_regeneration.dart`'s `resolveEnergyState`, the only function
/// that should ever advance [currentEnergy] forward in time. Never
/// mutate a field in place; always construct a new [EnergyState].
final class EnergyState extends Equatable {
  const EnergyState({
    required this.userId,
    required this.currentEnergy,
    required this.maxEnergy,
    required this.lastEnergyUpdateAt,
    required this.nextEnergyAt,
    required this.membershipType,
    required this.regenerationInterval,
  });

  final String userId;
  final int currentEnergy;
  final int maxEnergy;

  /// The instant [currentEnergy] was last known to be accurate — regen
  /// math always counts elapsed time from here, never from "now minus a
  /// remembered duration," so it stays correct across the app being
  /// closed and reopened. Only meaningful while `currentEnergy <
  /// maxEnergy`; once full, no timer is running and this value is
  /// treated as stale until the next spend restarts it (see
  /// `MockEnergyRepository.spendEnergy`).
  final DateTime lastEnergyUpdateAt;

  /// When the next energy point will be ready, or `null` if already at
  /// [maxEnergy]. A cached/derived display value — always recomputed by
  /// `resolveEnergyState`, never trusted as authoritative on its own.
  final DateTime? nextEnergyAt;

  final MembershipTier membershipType;

  /// How long one energy point takes to regenerate — 30 minutes per the
  /// product spec, kept as a field (not a hardcoded constant in the
  /// regeneration function) so a future membership tier or event could
  /// change the rate without touching the algorithm itself.
  final Duration regenerationInterval;

  @override
  List<Object?> get props => [
    userId,
    currentEnergy,
    maxEnergy,
    lastEnergyUpdateAt,
    nextEnergyAt,
    membershipType,
    regenerationInterval,
  ];
}

/// Defaults matching the product spec: max 20 energy, 2 for an unranked
/// match, 4 for ranked, one point back every 30 minutes, +4 for a
/// completed rewarded ad.
final class EnergyEconomyConfig extends Equatable {
  const EnergyEconomyConfig({
    this.maxEnergy = 20,
    this.goldMaxEnergy = 40,
    this.unrankedMatchCost = 2,
    this.rankedMatchCost = 4,
    this.regenerationInterval = const Duration(minutes: 30),
    this.rewardedAdEnergyAmount = 4,
  });

  final int maxEnergy;

  /// The cap Gold members get instead of [maxEnergy] — Gold raises the
  /// *capacity*, never grants a daily top-up to this amount (spec: "Gold,
  /// kullanıcıya her gün 40 enerji vermesin. Yalnızca maksimum kapasiteyi
  /// 40'a çıkarsın").
  final int goldMaxEnergy;
  final int unrankedMatchCost;
  final int rankedMatchCost;
  final Duration regenerationInterval;
  final int rewardedAdEnergyAmount;

  @override
  List<Object?> get props => [
    maxEnergy,
    goldMaxEnergy,
    unrankedMatchCost,
    rankedMatchCost,
    regenerationInterval,
    rewardedAdEnergyAmount,
  ];
}
