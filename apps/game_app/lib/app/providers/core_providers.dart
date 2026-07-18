import 'package:app_core/app_core.dart';
import 'package:auth_domain/auth_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:football_data/football_data.dart';
import 'package:game_engine/game_engine.dart';
import 'package:onboarding_domain/onboarding_domain.dart';
import 'package:profile_domain/profile_domain.dart';
import 'package:realtime_domain/realtime_domain.dart';
import 'package:shared_models/shared_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  return MockAuthRepository(sessionStorage: ref.watch(keyValueStoreProvider));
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

final realtimeGameRepositoryProvider = Provider<RealtimeGameRepository>(
  (ref) => LocalTwoPlayerSimulatorRealtimeGameRepository(),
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

final usernameValidatorProvider = Provider<UsernameValidator>(
  (ref) => const UsernameValidator(),
);
