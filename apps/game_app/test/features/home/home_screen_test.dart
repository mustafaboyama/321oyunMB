import 'package:app_core/app_core.dart';
import 'package:auth_domain/auth_domain.dart';
import 'package:daily_game_domain/daily_game_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/app/providers/auth_providers.dart';
import 'package:game_app/app/providers/core_providers.dart';
import 'package:game_app/app/widget_keys.dart';
import 'package:game_app/features/home/presentation/screens/home_screen.dart';
import 'package:game_app/features/matches/match_lobby_args.dart';
import 'package:game_app/features/matches/presentation/screens/match_lobby_screen.dart';
import 'package:game_engine/game_engine.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';
import 'package:realtime_domain/realtime_domain.dart';
import 'package:shared_models/shared_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_provider_scope.dart';

/// A tiny fixed [DailyGameRepository] double so daily-game-section tests
/// don't depend on the real clock or the real automatic-rotation formula —
/// each test only cares that the card and the button agree on one
/// `gameId`, not on which day of the rotation cycle "now" happens to be
/// (that math is covered by `daily_game_domain`'s own tests).
final class _FixedDailyGameRepository implements DailyGameRepository {
  _FixedDailyGameRepository(this._selection);

  final DailyGameSelection? _selection;

  @override
  Future<DailyGameSelection?> getDailyGame({
    required List<String> activeGameIdsInOrder,
    DateTime? date,
  }) async => _selection;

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

/// A [RealtimeGameRepository] that never schedules anything (no bot
/// join/ready/countdown timers) — the real
/// `LocalTwoPlayerSimulatorRealtimeGameRepository`'s pairing simulation
/// is already covered by `realtime_domain`'s own test suite; these Home
/// tests only care that Play Now navigates to the match lobby with the
/// right `gameId`, and a real timer-driven fake would leave pending
/// `Timer`s past the end of a test that doesn't pump long enough to
/// drain them (flutter_test asserts none remain at teardown).
final class _NoOpRealtimeGameRepository implements RealtimeGameRepository {
  @override
  Future<Room> createRoom({
    required String hostUserId,
    required String gameId,
    int maxPlayers = 2,
  }) async => Room(
    roomId: 'test-room',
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
        path: '/games/transfer-detective',
        builder: (context, state) =>
            const Scaffold(body: Text('Transfer Detective game')),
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
        path: '/market',
        builder: (context, state) => const Scaffold(body: Text('Market page')),
      ),
      GoRoute(
        path: '/matches/lobby',
        builder: (context, state) =>
            MatchLobbyScreen(args: state.extra! as MatchLobbyArgs),
      ),
    ],
  );

  /// Mirrors `buildTestContainer` (see `test/helpers/test_provider_scope.dart`)
  /// but additionally overrides [dailyGameRepositoryProvider] with a fixed
  /// double, so the daily-game section's tests can control exactly what
  /// "today's game" resolves to. Built inline, the same way the
  /// repository-call-count fixture elsewhere in this suite does, since
  /// Riverpod 3.x's `Override` type isn't nameable as a shared helper
  /// parameter type (see `test_provider_scope.dart`'s own doc comment).
  Future<ProviderContainer> buildHomeContainer({
    DailyGameSelection? dailyGameSelection,
    bool googleSignInConfigured = false,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    return ProviderContainer(
      overrides: [
        sharedPreferencesInstanceProvider.overrideWithValue(prefs),
        envConfigProvider.overrideWithValue(
          EnvConfig(
            environment: AppEnvironment.development,
            googleOauthClientId: googleSignInConfigured ? 'test-client-id' : '',
          ),
        ),
        keyValueStoreProvider.overrideWithValue(InMemoryKeyValueStore()),
        secureKeyValueStoreProvider.overrideWithValue(InMemoryKeyValueStore()),
        biometricAuthenticatorProvider.overrideWithValue(
          const UnsupportedBiometricAuthenticator(),
        ),
        dailyGameRepositoryProvider.overrideWithValue(
          _FixedDailyGameRepository(dailyGameSelection),
        ),
        realtimeGameRepositoryProvider.overrideWithValue(
          _NoOpRealtimeGameRepository(),
        ),
      ],
    );
  }

  Widget wrapHome(ProviderContainer container) => UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      theme: AppTheme.light(),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: buildRouter(),
    ),
  );

  /// A `MediaQuery` wrapper only overrides ambient *reads*; resizing
  /// `tester.view` is what makes the single-screen `Column` really lay out
  /// at this size — the same technique the pre-existing narrow-width
  /// overflow tests elsewhere in this repo use.
  void setViewSize(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets(
    'the old "welcome back" text is gone and the BrandLogo tile mark is '
    'shown instead',
    (tester) async {
      final container = await buildTestContainer();
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).continueAsGuest();
      setViewSize(tester, const Size(393, 852));

      await tester.pumpWidget(wrapHome(container));
      await tester.pumpAndSettle();

      expect(find.textContaining('hoş geldin'), findsNothing);
      expect(find.textContaining('Welcome back'), findsNothing);
      expect(find.byType(BrandLogo), findsOneWidget);
    },
  );

  testWidgets(
    'the home screen never scrolls: no ListView/SingleChildScrollView, and '
    'nothing overflows on an iPhone SE-sized narrow/short screen',
    (tester) async {
      final container = await buildTestContainer();
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).continueAsGuest();
      setViewSize(tester, const Size(320, 568));

      await tester.pumpWidget(wrapHome(container));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(homeScreenKey), findsOneWidget);
      expect(find.byType(ListView), findsNothing);
      expect(find.byType(SingleChildScrollView), findsNothing);
    },
  );

  testWidgets(
    'nothing overflows on an iPhone SE-sized screen for a signed-in user '
    'either — the worst-case layout with the wallet cluster, energy strip, '
    'and mode selector all visible at once',
    (tester) async {
      final container = await buildHomeContainer(
        googleSignInConfigured: true,
        dailyGameSelection: DailyGameSelection(
          date: DateTime.utc(2026, 1, 1),
          gameId: 'transfer_detective',
          timezone: 'Europe/Istanbul',
          source: DailyGameSource.automatic,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      );
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).signInWithGoogle();
      setViewSize(tester, const Size(320, 568));

      await tester.pumpWidget(wrapHome(container));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(homeScreenKey), findsOneWidget);
      expect(find.byKey(homeWalletClusterKey), findsOneWidget);
      expect(find.byKey(homeEnergyStripKey), findsOneWidget);
      expect(find.byKey(homeModeSelectorKey), findsOneWidget);
      expect(find.byType(ListView), findsNothing);
      expect(find.byType(SingleChildScrollView), findsNothing);
    },
  );

  testWidgets(
    'a guest sees a placeholder profile card that still opens Profile when '
    'tapped',
    (tester) async {
      final container = await buildTestContainer();
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).continueAsGuest();
      setViewSize(tester, const Size(393, 852));

      await tester.pumpWidget(wrapHome(container));
      await tester.pumpAndSettle();

      expect(find.byKey(homeProfileHeaderCardKey), findsOneWidget);

      await tester.tap(find.byKey(homeProfileHeaderCardKey));
      await tester.pumpAndSettle();

      expect(find.text('Profile page'), findsOneWidget);
    },
  );

  testWidgets(
    'an authenticated user sees their username and a Level/rank tier in '
    'the header card',
    (tester) async {
      final container = await buildTestContainer(googleSignInConfigured: true);
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).signInWithGoogle();
      setViewSize(tester, const Size(393, 852));

      await tester.pumpWidget(wrapHome(container));
      await tester.pumpAndSettle();

      expect(find.textContaining('@googleuser'), findsOneWidget);
      expect(find.textContaining('Lv.'), findsOneWidget);
    },
  );

  testWidgets(
    'tapping the wallet cluster opens Market (spec: the ticket indicator '
    'routes to Market\'s ticket section)',
    (tester) async {
      final container = await buildTestContainer(googleSignInConfigured: true);
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).signInWithGoogle();
      setViewSize(tester, const Size(393, 852));

      await tester.pumpWidget(wrapHome(container));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(homeWalletClusterKey));
      await tester.pumpAndSettle();

      expect(find.text('Market page'), findsOneWidget);
    },
  );

  testWidgets(
    'the daily game card and the Hemen Oyna button resolve to the same '
    'game, and tapping Play Now for a signed-in user opens the match '
    'lobby for that same gameId (spec: pairing must use the existing '
    'room/lobby system before the actual game screen opens)',
    (tester) async {
      final container = await buildHomeContainer(
        googleSignInConfigured: true,
        dailyGameSelection: DailyGameSelection(
          date: DateTime.utc(2026, 1, 1),
          gameId: 'transfer_detective',
          timezone: 'Europe/Istanbul',
          source: DailyGameSource.automatic,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      );
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).signInWithGoogle();
      setViewSize(tester, const Size(393, 852));

      await tester.pumpWidget(wrapHome(container));
      await tester.pumpAndSettle();

      expect(find.byKey(homeDailyGameCardKey), findsOneWidget);
      expect(find.byKey(homePlayNowButtonKey), findsOneWidget);
      expect(find.text('Transfer Detective'), findsOneWidget);

      // Not `pumpAndSettle`: the lobby's own start-countdown ring runs a
      // perpetual decorative animation once pairing completes (same
      // reasoning as `StartCountdownOverlay`'s own tests) — a couple of
      // bounded pumps are enough to observe the lobby screen itself.
      await tester.tap(find.byKey(homePlayNowButtonKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(MatchLobbyScreen), findsOneWidget);
      final lobby = tester.widget<MatchLobbyScreen>(
        find.byType(MatchLobbyScreen),
      );
      expect(lobby.args.gameId, 'transfer_detective');
      expect(lobby.args.targetRoute, '/games/transfer-detective');
    },
  );

  testWidgets(
    'tapping Play Now with insufficient energy offers Watch Ad / Go to '
    'Market / Cancel instead of starting the match, and Cancel dismisses '
    'without navigating or spending anything further',
    (tester) async {
      final container = await buildHomeContainer(
        googleSignInConfigured: true,
        dailyGameSelection: DailyGameSelection(
          date: DateTime.utc(2026, 1, 1),
          gameId: 'transfer_detective',
          timezone: 'Europe/Istanbul',
          source: DailyGameSource.automatic,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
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
      await container
          .read(energyRepositoryProvider)
          .spendEnergy(userId: userId, amount: 20, requestId: 'drain-all');

      // Not `pumpAndSettle`: while the insufficient-energy sheet awaits
      // the user's choice, "Hemen Oyna" sits in its `isLoading` state
      // (an indeterminate `CircularProgressIndicator` that never
      // settles) — same reasoning as the guest auth-gate test above.
      await tester.tap(find.byKey(homePlayNowButtonKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      expect(find.text(l10n.homeInsufficientEnergyTitle), findsOneWidget);
      expect(find.text('Transfer Detective game'), findsNothing);

      await tester.tap(find.text(l10n.commonCancel));
      await tester.pumpAndSettle();

      expect(find.text(l10n.homeInsufficientEnergyTitle), findsNothing);
      expect(find.text('Transfer Detective game'), findsNothing);
      final balanceAfterCancel = await container
          .read(energyRepositoryProvider)
          .getEnergyState(userId);
      expect(balanceAfterCancel.currentEnergy, 0);
    },
  );

  testWidgets(
    'a manual admin override is what the daily game section shows — it '
    'reads through the single dailyGameProvider, not a separate '
    'computation',
    (tester) async {
      final container = await buildHomeContainer(
        dailyGameSelection: DailyGameSelection(
          date: DateTime.utc(2026, 1, 1),
          gameId: 'one_club_players',
          timezone: 'Europe/Istanbul',
          source: DailyGameSource.manual,
          createdBy: 'admin1',
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      );
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).continueAsGuest();
      setViewSize(tester, const Size(393, 852));

      await tester.pumpWidget(wrapHome(container));
      await tester.pumpAndSettle();

      expect(find.text('One-Club Players'), findsOneWidget);
    },
  );

  testWidgets(
    'an empty active catalogue shows a non-crashing empty state instead '
    'of a blank or broken screen',
    (tester) async {
      final container = await buildHomeContainer(dailyGameSelection: null);
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).continueAsGuest();
      setViewSize(tester, const Size(393, 852));

      await tester.pumpWidget(wrapHome(container));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(homeDailyGameCardKey), findsOneWidget);
      expect(find.byKey(homePlayNowButtonKey), findsOneWidget);

      final button = tester.widget<PrimaryGameButton>(
        find.byKey(homePlayNowButtonKey),
      );
      expect(button.onPressed, isNull);
    },
  );

  testWidgets(
    'a guest tapping Play Now sees the existing auth gate instead of the '
    'game opening directly',
    (tester) async {
      final container = await buildHomeContainer(
        dailyGameSelection: DailyGameSelection(
          date: DateTime.utc(2026, 1, 1),
          gameId: 'transfer_detective',
          timezone: 'Europe/Istanbul',
          source: DailyGameSource.automatic,
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      );
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).continueAsGuest();
      setViewSize(tester, const Size(393, 852));

      await tester.pumpWidget(wrapHome(container));
      await tester.pumpAndSettle();

      // Not `pumpAndSettle`: while the gate awaits the user's choice, the
      // "Hemen Oyna" button sits in its `isLoading` state, which renders
      // an indeterminate `CircularProgressIndicator` — an animation that
      // never settles, so `pumpAndSettle` would time out here even though
      // nothing is actually wrong. A few bounded pumps are enough to let
      // the modal's own entrance animation finish.
      await tester.tap(find.byKey(homePlayNowButtonKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Transfer Detective game'), findsNothing);
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      expect(find.text(l10n.authGateTitle), findsOneWidget);
    },
  );
}
