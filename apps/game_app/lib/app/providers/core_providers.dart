import 'package:achievement_domain/achievement_domain.dart';
import 'package:app_core/app_core.dart';
import 'package:auth_domain/auth_domain.dart';
import 'package:daily_game_domain/daily_game_domain.dart';
import 'package:energy_domain/energy_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:football_data/football_data.dart';
import 'package:game_engine/game_engine.dart';
import 'package:leaderboard_domain/leaderboard_domain.dart';
import 'package:notification_domain/notification_domain.dart';
import 'package:onboarding_domain/onboarding_domain.dart';
import 'package:profile_domain/profile_domain.dart';
import 'package:realtime_domain/realtime_domain.dart';
import 'package:shared_models/shared_models.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:store_domain/store_domain.dart';
import 'package:tournament_domain/tournament_domain.dart';

import 'local_auth_biometric_authenticator.dart';
import 'secure_key_value_store.dart';

/// The composition root (spec/`docs/architecture.md` §3): every concrete
/// mock repository is constructed exactly once, here, behind its abstract
/// interface. No screen or controller ever imports a `Mock*` class
/// directly.
///
/// [sharedPreferencesInstanceProvider] must be overridden in `main()` with
/// the awaited `SharedPreferences` instance before `runApp` — every other
/// provider in this file depends on it transitively.
final sharedPreferencesInstanceProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'sharedPreferencesInstanceProvider must be overridden in main()',
  );
});

final envConfigProvider = Provider<EnvConfig>((ref) {
  throw UnimplementedError('envConfigProvider must be overridden in main()');
});

final keyValueStoreProvider = Provider<KeyValueStore>((ref) {
  throw UnimplementedError(
    'keyValueStoreProvider must be overridden in main()',
  );
});

/// Secure-storage-backed [KeyValueStore] (iOS Keychain / Android Keystore)
/// used only for "remember me" sessions and the biometric-login flag —
/// never for general app state, which stays on [keyValueStoreProvider]'s
/// plain `shared_preferences` backing. No async construction is needed
/// (unlike `SharedPreferences.getInstance()`), so this can be built
/// directly here rather than requiring a `main()` override.
final secureKeyValueStoreProvider = Provider<KeyValueStore>(
  (ref) => const SecureKeyValueStore(FlutterSecureStorage()),
);

final biometricAuthenticatorProvider = Provider<BiometricAuthenticator>(
  (ref) => LocalAuthBiometricAuthenticator(),
);

final loggerProvider = Provider<Logger>((ref) => const ConsoleLogger());

final failureMessageMapperProvider = Provider<FailureMessageMapper>(
  (ref) => const FailureMessageMapper(),
);

final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  final env = ref.watch(envConfigProvider);
  return env.isDevelopment
      ? const DebugConsoleAnalyticsAdapter()
      : const NoOpAnalyticsAdapter();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final env = ref.watch(envConfigProvider);
  return MockAuthRepository(
    persistentSessionStorage: ref.watch(secureKeyValueStoreProvider),
    googleSignInConfigured: env.googleOauthClientId.isNotEmpty,
    appleSignInConfigured: env.appleSignInServiceId.isNotEmpty,
  );
});

final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  return MockOnboardingRepository(store: ref.watch(keyValueStoreProvider));
});

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => MockProfileRepository(),
);

final footballDataRepositoryProvider = Provider<FootballDataRepository>(
  (ref) => MockFootballDataProvider(),
);

/// The full player pool, fetched once and shared — used by any screen
/// that needs client-side name search (e.g. Team Intersection's/Guess
/// the Player's answer autocomplete) without re-querying the repository
/// on every keystroke. Safe to hold in memory: the pool is a few
/// thousand small value objects, not a paginated production dataset.
final allFootballPlayersProvider = FutureProvider<List<FootballPlayer>>(
  (ref) =>
      ref.watch(footballDataRepositoryProvider).getPlayers(const PlayerQuery()),
);

final realtimeGameRepositoryProvider = Provider<RealtimeGameRepository>(
  (ref) => LocalTwoPlayerSimulatorRealtimeGameRepository(),
);

final leaderboardRepositoryProvider = Provider<LeaderboardRepository>(
  (ref) => MockLeaderboardRepository(),
);

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => MockNotificationRepository(),
);

/// Single source of truth for ticket amounts (daily free tickets, the
/// email-verification reward, ...) — both [tournamentRepositoryProvider]
/// and any UI that needs to *display* an amount (e.g.
/// `EmailVerificationCard`'s "+{count} bonus ticket" text) read the same
/// value from here, so the displayed number can never drift from what's
/// actually granted.
final ticketEconomyConfigProvider = Provider<TicketEconomyConfig>(
  (ref) => const TicketEconomyConfig(),
);

/// Scaffolded-only (spec §29) — the only current consumer is the
/// email-verification reward grant (see `EmailVerificationCard`), not a
/// full tournaments UI yet.
final tournamentRepositoryProvider = Provider<TournamentRepository>(
  (ref) => MockTournamentRepository(
    store: ref.watch(keyValueStoreProvider),
    config: ref.watch(ticketEconomyConfigProvider),
  ),
);

final transferDetectiveGeneratorProvider = Provider<TransferDetectiveGenerator>(
  (ref) =>
      TransferDetectiveGenerator(ref.watch(footballDataRepositoryProvider)),
);

final oneClubPlayersGeneratorProvider = Provider<OneClubPlayersGenerator>(
  (ref) => OneClubPlayersGenerator(ref.watch(footballDataRepositoryProvider)),
);

final careerBreakpointGeneratorProvider = Provider<CareerBreakpointGenerator>(
  (ref) => CareerBreakpointGenerator(ref.watch(footballDataRepositoryProvider)),
);

final teamIntersectionGeneratorProvider = Provider<TeamIntersectionGenerator>(
  (ref) => TeamIntersectionGenerator(ref.watch(footballDataRepositoryProvider)),
);

final guessPlayerGeneratorProvider = Provider<GuessPlayerGenerator>(
  (ref) => GuessPlayerGenerator(ref.watch(footballDataRepositoryProvider)),
);

final missingClubGeneratorProvider = Provider<MissingClubGenerator>(
  (ref) => MissingClubGenerator(ref.watch(footballDataRepositoryProvider)),
);

final usernameValidatorProvider = Provider<UsernameValidator>(
  (ref) => const UsernameValidator(),
);

/// The Günün Oyunu rotation's epoch — see `DailyGameConfig`'s doc
/// comment. A single provider (rather than a literal inside
/// `dailyGameRepositoryProvider`) so a future admin "change the epoch"
/// capability, or a `--dart-define` override, has one obvious place to
/// plug into.
final dailyGameConfigProvider = Provider<DailyGameConfig>(
  (ref) => DailyGameConfig(),
);

final dailyGameRepositoryProvider = Provider<DailyGameRepository>((ref) {
  return MockDailyGameRepository(
    store: ref.watch(keyValueStoreProvider),
    config: ref.watch(dailyGameConfigProvider),
  );
});

/// Single source of truth for energy amounts (max energy, match costs,
/// regen interval, ad-reward amount) — mirrors
/// [ticketEconomyConfigProvider]'s role so a displayed cost/reward can
/// never drift from what the repository actually enforces.
final energyEconomyConfigProvider = Provider<EnergyEconomyConfig>(
  (ref) => const EnergyEconomyConfig(),
);

final energyRepositoryProvider = Provider<EnergyRepository>(
  (ref) => MockEnergyRepository(
    store: ref.watch(keyValueStoreProvider),
    config: ref.watch(energyEconomyConfigProvider),
  ),
);

/// Development builds get a rewarded ad that always completes after a
/// short simulated delay; every other build gets the safe
/// [UnavailableRewardedAdAdapter] default until a real ad SDK/provider is
/// chosen — never a fabricated "always succeeds" ad outside development
/// (see `docs/unresolved-decisions.md`).
final rewardedAdAdapterProvider = Provider<RewardedAdAdapter>((ref) {
  final env = ref.watch(envConfigProvider);
  return env.isDevelopment
      ? const MockRewardedAdAdapter()
      : const UnavailableRewardedAdAdapter();
});

/// Single source of truth for Elo K-factors and margin-multiplier tiers
/// — never hardcode either inline in a widget/service.
final eloConfigProvider = Provider<EloConfig>((ref) => const EloConfig());

/// Owns both independent Elo tracks (Ranked, Tournament) and the audit
/// trail of every settled match — see `docs/matches-and-rating.md`.
final matchSettlementRepositoryProvider = Provider<MatchSettlementRepository>(
  (ref) => MockMatchSettlementRepository(
    store: ref.watch(keyValueStoreProvider),
    config: ref.watch(eloConfigProvider),
  ),
);

/// Every purchasable SKU and its dev placeholder price — never hardcode
/// either in a widget; see `ProductCatalogConfig`'s own doc comment.
final productCatalogConfigProvider = Provider<ProductCatalogConfig>(
  (ref) => const ProductCatalogConfig(),
);

/// Development builds get a purchase adapter that always completes; every
/// other build gets the safe [UnavailablePurchaseAdapter] default until a
/// real store SDK/provider is chosen — never a fabricated "always
/// succeeds" purchase outside development (exact mirror of
/// [rewardedAdAdapterProvider]; see `docs/unresolved-decisions.md`).
final purchaseAdapterProvider = Provider<PurchaseAdapter>((ref) {
  final env = ref.watch(envConfigProvider);
  return env.isDevelopment
      ? const MockPurchaseAdapter()
      : const UnavailablePurchaseAdapter();
});

final goldMembershipRepositoryProvider = Provider<GoldMembershipRepository>(
  (ref) =>
      MockGoldMembershipRepository(store: ref.watch(keyValueStoreProvider)),
);

final achievementRepositoryProvider = Provider<AchievementRepository>(
  (ref) => MockAchievementRepository(),
);

final purchaseRepositoryProvider = Provider<PurchaseRepository>(
  (ref) => MockPurchaseRepository(
    store: ref.watch(keyValueStoreProvider),
    adapter: ref.watch(purchaseAdapterProvider),
    catalog: ref.watch(productCatalogConfigProvider),
    energyRepository: ref.watch(energyRepositoryProvider),
    tournamentRepository: ref.watch(tournamentRepositoryProvider),
    goldMembershipRepository: ref.watch(goldMembershipRepositoryProvider),
    energyEconomyConfig: ref.watch(energyEconomyConfigProvider),
  ),
);
