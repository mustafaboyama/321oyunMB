import 'package:app_core/app_core.dart';
import 'package:auth_domain/auth_domain.dart';
import 'package:daily_game_domain/daily_game_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/app/providers/auth_providers.dart';
import 'package:game_app/app/providers/core_providers.dart';
import 'package:game_app/app/providers/energy_providers.dart';
import 'package:game_app/app/widget_keys.dart';
import 'package:game_app/features/games/missing_club/presentation/controllers/missing_club_controller.dart';
import 'package:game_app/features/games/missing_club/presentation/screens/missing_club_screen.dart';
import 'package:game_app/features/home/presentation/screens/home_screen.dart';
import 'package:game_app/features/matches/match_lobby_args.dart';
import 'package:game_app/features/matches/presentation/screens/match_lobby_screen.dart';
import 'package:game_engine/game_engine.dart';
import 'package:go_router/go_router.dart';
import 'package:leaderboard_domain/leaderboard_domain.dart';
import 'package:localization/localization.dart';
import 'package:realtime_domain/realtime_domain.dart';
import 'package:shared_models/shared_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Fixed to `missing_club` — a single-tap-to-answer game, the simplest of
/// the 6 playable games to drive through in a widget test.
final class _FixedDailyGameRepository implements DailyGameRepository {
  @override
  Future<DailyGameSelection?> getDailyGame({
    required List<String> activeGameIdsInOrder,
    DateTime? date,
  }) async => DailyGameSelection(
    date: DateTime.utc(2026, 1, 1),
    gameId: 'missing_club',
    timezone: 'Europe/Istanbul',
    source: DailyGameSource.automatic,
    createdAt: DateTime.utc(2026, 1, 1),
  );

  @override
  Future<DailyGameSelection> setManualDailyGame({
    required DateTime date,
    required String gameId,
    required String createdBy,
  }) async => throw UnimplementedError();

  @override
  Future<void> clearManualDailyGame(DateTime date) async =>
      throw UnimplementedError();

  @override
  Future<DailyGameSelection?> getManualOverride(DateTime date) async => null;
}

void main() {
  GoRouter buildRouter() => GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const Scaffold(body: Text('Profile page')),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) =>
            const Scaffold(body: Text('Register page')),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const Scaffold(body: Text('Sign in page')),
      ),
      GoRoute(
        path: '/matches/lobby',
        builder: (context, state) =>
            MatchLobbyScreen(args: state.extra! as MatchLobbyArgs),
      ),
      GoRoute(
        path: '/games/missing-club',
        builder: (context, state) => const _RealMissingClubRoute(),
      ),
    ],
  );

  Future<ProviderContainer> buildContainer({
    RealtimeGameRepository? realtimeGameRepository,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    return ProviderContainer(
      overrides: [
        sharedPreferencesInstanceProvider.overrideWithValue(prefs),
        envConfigProvider.overrideWithValue(
          const EnvConfig(
            environment: AppEnvironment.development,
            googleOauthClientId: 'test-client-id',
          ),
        ),
        keyValueStoreProvider.overrideWithValue(InMemoryKeyValueStore()),
        secureKeyValueStoreProvider.overrideWithValue(InMemoryKeyValueStore()),
        biometricAuthenticatorProvider.overrideWithValue(
          const UnsupportedBiometricAuthenticator(),
        ),
        dailyGameRepositoryProvider.overrideWithValue(
          _FixedDailyGameRepository(),
        ),
        // Real pairing simulator, just with near-zero delays so pumping
        // a widget test through the full pairing sequence is fast and
        // bounded rather than waiting out the real default durations —
        // unless a test supplies its own double (e.g. one that never
        // pairs, for testing cancellation).
        realtimeGameRepositoryProvider.overrideWithValue(
          realtimeGameRepository ??
              LocalTwoPlayerSimulatorRealtimeGameRepository(
                botJoinDelay: const Duration(milliseconds: 1),
                botReadyDelay: const Duration(milliseconds: 1),
                countdownDuration: const Duration(milliseconds: 1),
              ),
        ),
      ],
    );
  }

  Widget wrapHome(ProviderContainer container) => UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: buildRouter(),
    ),
  );

  void setViewSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  /// Disables every `StartCountdownOverlay` in this test (the lobby's own
  /// decorative one, and the pushed game screen's) so both finish on the
  /// next frame instead of running their real ~2.4s animated sequence —
  /// this test cares about the match-settlement wiring, not the
  /// countdown visuals (already covered by `start_countdown_overlay_test.dart`).
  void disableAnimations(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  Future<void> playThroughToLobbyResult(
    WidgetTester tester,
    ProviderContainer container,
  ) async {
    await tester.tap(find.byKey(homePlayNowButtonKey));
    // Bounded pumps (not pumpAndSettle — the lobby's decorative ring is a
    // perpetual `AnimationController`, same reasoning as elsewhere in
    // this suite): drain the pairing sequence and the instant
    // (disabled-animation) countdown, landing on the pushed game screen.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }

    expect(find.byType(_RealMissingClubRoute), findsOneWidget);

    final question = container
        .read(missingClubControllerProvider)
        .value!
        .question;
    final correctTeam = question.options.firstWhere(
      (team) => team.internalId == question.correctTeamId,
    );
    await tester.tap(find.text(correctTeam.name));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    // Back to the lobby, which has been settling the match in the
    // background this whole time.
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
  }

  testWidgets('an unranked match never changes Ranked Elo, even after a real '
      'match is played through the lobby', (tester) async {
    final container = await buildContainer();
    addTearDown(container.dispose);
    await container.read(authRepositoryProvider).signInWithGoogle();
    // Wait for the controller's own `build()` to resolve (to the
    // default, unranked) before calling `select` — otherwise a
    // still-in-flight `build()` can resolve *after* `select` and
    // clobber it back to the default.
    await container.read(matchModeSelectionControllerProvider.future);
    await container
        .read(matchModeSelectionControllerProvider.notifier)
        .select(MatchMode.unranked);
    setViewSize(tester, const Size(393, 852));
    disableAnimations(tester);

    await tester.pumpWidget(wrapHome(container));
    await tester.pumpAndSettle();

    await playThroughToLobbyResult(tester, container);

    final userId =
        (container.read(authSessionProvider).value as AuthenticatedSession)
            .user
            .internalId
            .value;
    final rating = await container
        .read(matchSettlementRepositoryProvider)
        .getCurrentRating(userId: userId, ratingType: RatingType.ranked);
    expect(rating, 1000, reason: 'unranked must never touch Ranked Elo');

    final records = await container
        .read(matchSettlementRepositoryProvider)
        .getMatchRecordsForUser(userId: userId, gameId: 'missing_club');
    expect(records, hasLength(1));
    expect(records.single.strategyType, 'UnrankedNoRatingStrategy');
  });

  testWidgets('a ranked match settles through the lobby and records a '
      'RankedEloStrategy match, changing only Ranked Elo', (tester) async {
    final container = await buildContainer();
    addTearDown(container.dispose);
    await container.read(authRepositoryProvider).signInWithGoogle();
    await container.read(matchModeSelectionControllerProvider.future);
    await container
        .read(matchModeSelectionControllerProvider.notifier)
        .select(MatchMode.ranked);
    setViewSize(tester, const Size(393, 852));
    disableAnimations(tester);

    await tester.pumpWidget(wrapHome(container));
    await tester.pumpAndSettle();

    await playThroughToLobbyResult(tester, container);

    final userId =
        (container.read(authSessionProvider).value as AuthenticatedSession)
            .user
            .internalId
            .value;
    final records = await container
        .read(matchSettlementRepositoryProvider)
        .getMatchRecordsForUser(userId: userId, gameId: 'missing_club');
    expect(records, hasLength(1));
    expect(records.single.strategyType, 'RankedEloStrategy');
    expect(records.single.mode, MatchMode.ranked);

    final tournamentRating = await container
        .read(matchSettlementRepositoryProvider)
        .getCurrentRating(userId: userId, ratingType: RatingType.tournament);
    expect(
      tournamentRating,
      1000,
      reason: 'a ranked match must never touch Tournament Elo',
    );
  });

  testWidgets(
    'cancelling from the lobby before an opponent is found refunds the '
    'spent energy',
    (tester) async {
      final container = await buildContainer(
        realtimeGameRepository: _StuckRealtimeGameRepository(),
      );
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).signInWithGoogle();
      setViewSize(tester, const Size(393, 852));

      await tester.pumpWidget(wrapHome(container));
      await tester.pumpAndSettle();

      final userId =
          (container.read(authSessionProvider).value as AuthenticatedSession)
              .user
              .internalId
              .value;
      final energyBefore = await container
          .read(energyRepositoryProvider)
          .getEnergyState(userId);

      await tester.tap(find.byKey(homePlayNowButtonKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(MatchLobbyScreen), findsOneWidget);
      final energyAfterSpend = await container
          .read(energyRepositoryProvider)
          .getEnergyState(userId);
      expect(
        energyAfterSpend.currentEnergy,
        lessThan(energyBefore.currentEnergy),
      );

      await tester.tap(find.text('Cancel'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final energyAfterCancel = await container
          .read(energyRepositoryProvider)
          .getEnergyState(userId);
      expect(energyAfterCancel.currentEnergy, energyBefore.currentEnergy);
    },
  );
}

/// A [RealtimeGameRepository] whose room never becomes full (no bot ever
/// joins) — used to exercise the lobby's Cancel-before-pairing path
/// deterministically.
final class _StuckRealtimeGameRepository implements RealtimeGameRepository {
  @override
  Future<Room> createRoom({
    required String hostUserId,
    required String gameId,
    int maxPlayers = 2,
  }) async => Room(
    roomId: 'stuck-room',
    hostUserId: hostUserId,
    gameId: gameId,
    maxPlayers: maxPlayers,
    memberUserIds: [hostUserId],
    readyUserIds: const {},
    phase: RoomPhase.waitingForPlayers,
    matchSeed: const MatchSeed(1),
    totalQuestions: 1,
    currentQuestionIndex: 0,
  );

  @override
  Stream<Room> observeRoom(String roomId) => const Stream.empty();

  @override
  Future<Room> joinRoom({required String roomId, required String userId}) =>
      throw UnimplementedError();

  @override
  Future<void> leaveRoom({required String roomId, required String userId}) =>
      throw UnimplementedError();

  @override
  Future<void> setReady({
    required String roomId,
    required String userId,
    required bool isReady,
  }) async {}

  @override
  Future<void> submitAnswer({
    required String roomId,
    required String userId,
    required int questionIndex,
    required bool isCorrect,
    required Duration elapsed,
  }) => throw UnimplementedError();

  @override
  Future<RoomMatchResult?> getResult(String roomId) async => null;

  @override
  Future<Room> reconnect({required String roomId, required String userId}) =>
      throw UnimplementedError();
}

/// A thin, identifiable wrapper around the real `MissingClubScreen` so
/// this test can assert "the real game screen was reached" by widget
/// type without colliding with `MissingClubScreen`'s own type in case
/// other tests search for it.
class _RealMissingClubRoute extends StatelessWidget {
  const _RealMissingClubRoute();

  @override
  Widget build(BuildContext context) => const MissingClubScreen();
}
