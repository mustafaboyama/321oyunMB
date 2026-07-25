import 'package:auth_domain/auth_domain.dart';
import 'package:energy_domain/energy_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:leaderboard_domain/leaderboard_domain.dart' show MatchMode;

import 'auth_providers.dart';
import 'core_providers.dart';

// `MatchMode` now lives in `leaderboard_domain` (a pure-Dart domain
// package can select an Elo strategy by mode; the app can't be a
// dependency of a domain package) — re-exported here so every existing
// `import 'energy_providers.dart'` call site that references `MatchMode`
// keeps working unchanged.
export 'package:leaderboard_domain/leaderboard_domain.dart' show MatchMode;

/// `null` for a guest/unauthenticated session — mirrors `profileProvider`'s
/// shape. Also reconciles the energy cap to the resolved Gold status
/// before returning (spec: Gold raises the cap to 40, expiry drops it
/// back to 20) — the same lazy "reconcile-then-read" shape already used
/// for the daily free-ticket grant (`ticketSummaryProvider`), since this
/// mock-only app has no background job to do it proactively.
/// `GoldMembershipRepository` deliberately knows nothing about energy;
/// this provider is the one place that compares the two and syncs them.
final energyStateProvider = FutureProvider<EnergyState?>((ref) async {
  final session = ref.watch(authSessionProvider).value;
  if (session is! AuthenticatedSession) return null;

  final userId = session.user.internalId.value;
  final energyRepository = ref.watch(energyRepositoryProvider);
  final config = ref.watch(energyEconomyConfigProvider);

  final goldStatus = await ref
      .watch(goldMembershipRepositoryProvider)
      .getStatus(userId);
  var state = await energyRepository.getEnergyState(userId);

  final expectedMax = goldStatus.isActive
      ? config.goldMaxEnergy
      : config.maxEnergy;
  if (state.maxEnergy != expectedMax) {
    state = await energyRepository.setMaxEnergy(
      userId: userId,
      maxEnergy: expectedMax,
    );
  }
  return state;
});

/// The user's last-picked [MatchMode], remembered across launches (spec:
/// "kullanıcının son seçtiği mod hatırlanabilir") — mirrors
/// `LocaleController`'s persisted-preference shape, defaulting to
/// [MatchMode.unranked] until a stored choice loads.
final class MatchModeSelectionController extends AsyncNotifier<MatchMode> {
  static const _key = 'game_app.match_mode_selection';

  @override
  Future<MatchMode> build() async {
    final raw = await ref.watch(keyValueStoreProvider).read(_key);
    return raw == MatchMode.ranked.name ? MatchMode.ranked : MatchMode.unranked;
  }

  Future<void> select(MatchMode mode) async {
    state = AsyncData(mode);
    await ref.read(keyValueStoreProvider).write(_key, mode.name);
  }
}

final matchModeSelectionControllerProvider =
    AsyncNotifierProvider<MatchModeSelectionController, MatchMode>(
      MatchModeSelectionController.new,
    );

/// Shows the rewarded ad and, only on a genuinely completed view, grants
/// the configured energy reward — shared by every "watch ad" entry point
/// (the Home energy card and the insufficient-energy choice sheet) so
/// there is exactly one place that decides when a reward is earned.
/// Returns `true` if energy was granted. A no-op (returns `false`) for a
/// guest session, an unavailable ad (e.g. [UnavailableRewardedAdAdapter]
/// in a non-development build), or an ad that wasn't watched to
/// completion — never grants on close/skip.
Future<bool> watchRewardedAdForEnergy(WidgetRef ref) async {
  final session = ref.read(authSessionProvider).value;
  if (session is! AuthenticatedSession) return false;
  final userId = session.user.internalId.value;

  final result = await ref
      .read(rewardedAdAdapterProvider)
      .showRewardedAd(placementId: 'energy_topup');
  if (!result.isCompleted) return false;

  final config = ref.read(energyEconomyConfigProvider);
  await ref
      .read(energyRepositoryProvider)
      .grantEnergy(
        userId: userId,
        amount: config.rewardedAdEnergyAmount,
        reason: EnergyTransactionReason.adReward,
        requestId: 'ad-$userId-${DateTime.now().microsecondsSinceEpoch}',
      );
  ref.invalidate(energyStateProvider);
  return true;
}
