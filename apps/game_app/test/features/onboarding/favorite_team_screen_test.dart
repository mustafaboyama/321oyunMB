import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:football_data/football_data.dart';
import 'package:game_app/app/providers/core_providers.dart';
import 'package:game_app/features/onboarding/presentation/screens/favorite_team_screen.dart';
import 'package:localization/localization.dart';
import 'package:shared_models/shared_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Counts calls to [getTeams] to prove `footballTeamsProvider` keeps a
/// stable identity across rebuilds — before the fix, `FavoriteTeamScreen`
/// built a fresh `FutureProvider.autoDispose` inline in `build()`, so
/// every `setState` from the search field's `onChanged` re-fetched the
/// whole team list.
final class _CountingFootballDataRepository implements FootballDataRepository {
  _CountingFootballDataRepository(this._delegate);
  final FootballDataRepository _delegate;
  int getTeamsCallCount = 0;

  @override
  Future<List<FootballTeam>> getTeams(TeamQuery query) {
    getTeamsCallCount++;
    return _delegate.getTeams(query);
  }

  @override
  Future<List<FootballPlayer>> getPlayers(PlayerQuery query) =>
      _delegate.getPlayers(query);

  @override
  Future<List<PlayerCareerEntry>> getPlayerCareer(String internalPlayerId) =>
      _delegate.getPlayerCareer(internalPlayerId);

  @override
  Future<List<PlayerStatistics>> getPlayerStatistics(
    PlayerStatisticsQuery query,
  ) => _delegate.getPlayerStatistics(query);

  @override
  Future<List<FootballCompetition>> getCompetitions() =>
      _delegate.getCompetitions();

  @override
  Future<List<FootballSeason>> getSeasons(String competitionId) =>
      _delegate.getSeasons(competitionId);
}

void main() {
  testWidgets(
    'typing repeatedly into the team search field calls getTeams exactly '
    'once, not once per keystroke',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final footballDataRepository = _CountingFootballDataRepository(
        MockFootballDataProvider(),
      );

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesInstanceProvider.overrideWithValue(prefs),
          envConfigProvider.overrideWithValue(
            const EnvConfig(environment: AppEnvironment.development),
          ),
          keyValueStoreProvider.overrideWithValue(InMemoryKeyValueStore()),
          // Without this, anything that transitively watches
          // `authRepositoryProvider` falls through to the real
          // `SecureKeyValueStore`/`FlutterSecureStorage()` default, whose
          // platform channel has no test handler registered and hangs
          // instead of failing fast. See `buildTestContainer()` for the
          // same override applied to every other widget test.
          secureKeyValueStoreProvider.overrideWithValue(
            InMemoryKeyValueStore(),
          ),
          biometricAuthenticatorProvider.overrideWithValue(
            const UnsupportedBiometricAuthenticator(),
          ),
          footballDataRepositoryProvider.overrideWithValue(
            footballDataRepository,
          ),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: FavoriteTeamScreen(onDone: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(footballDataRepository.getTeamsCallCount, 1);

      // This is the exact original repro: each keystroke calls
      // `setState(() => _search = value)`, rebuilding the screen. With
      // the old inline-provider bug, each of these would have kicked off
      // another `getTeams` call.
      await tester.enterText(find.byType(TextField), 'a');
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'ar');
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'ars');
      await tester.pump();
      await tester.pumpAndSettle();

      expect(footballDataRepository.getTeamsCallCount, 1);
    },
  );
}
