import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:onboarding_domain/onboarding_domain.dart';

import '../../features/auth/presentation/screens/complete_profile_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/games/career_breakpoint/presentation/screens/career_breakpoint_screen.dart';
import '../../features/games/catalogue/presentation/screens/game_catalogue_screen.dart';
import '../../features/games/common/practice_game_args.dart';
import '../../features/games/guess_player/presentation/screens/guess_player_screen.dart';
import '../../features/games/missing_club/presentation/screens/missing_club_screen.dart';
import '../../features/games/one_club_players/presentation/screens/one_club_players_screen.dart';
import '../../features/games/team_intersection/presentation/screens/team_intersection_screen.dart';
import '../../features/games/transfer_detective/presentation/screens/transfer_detective_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/market/presentation/screens/market_screen.dart';
import '../../features/matches/match_lobby_args.dart';
import '../../features/matches/presentation/screens/match_lobby_screen.dart';
import '../../features/onboarding/presentation/screens/favorite_team_screen.dart';
import '../../features/onboarding/presentation/screens/tutorial_screen.dart';
import '../../features/onboarding/presentation/screens/welcome_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/tournament/presentation/screens/tournament_screen.dart';
import '../../shell/presentation/widgets/app_shell.dart';
import '../providers/auth_providers.dart';
import '../providers/core_providers.dart';
import '../providers/locale_providers.dart';
import '../providers/onboarding_providers.dart';
import 'coming_soon_route.dart';

const Set<String> _authFlowRoutes = {
  '/welcome',
  '/register',
  '/sign-in',
  '/forgot-password',
};

/// The full redirect state machine for spec §6's flow: Splash → Welcome
/// (no standalone language screen — language now lives in a picker on the
/// welcome screen itself) → guest/sign-in/register → tutorial → home.
/// Favorite team and interests are NOT part of this mandatory sequence —
/// favorite team is an on-demand editor reachable from Profile, and
/// interests has no UI entry point at all today (see
/// `docs/unresolved-decisions.md`). Returning users skip already-completed
/// steps; returning guests keep their language and guest state (spec:
/// "Returning guest users should preserve the selected language and guest
/// browsing state"). A user with a valid stored session never sees
/// Welcome at all — it falls straight through to the switch below and on
/// to Home (or any still-pending onboarding step).
Future<String?> _redirect(Ref ref, GoRouterState state) async {
  final location = state.matchedLocation;

  final sessionAsync = ref.read(authSessionProvider);
  final localeAsync = ref.read(localeControllerProvider);
  if (!sessionAsync.hasValue || !localeAsync.hasValue) {
    return location == '/splash' ? null : '/splash';
  }

  if (location == '/splash') {
    return '/welcome';
  }

  final session = sessionAsync.value!;
  return switch (session) {
    UnauthenticatedSession() =>
      _authFlowRoutes.contains(location) ? null : '/welcome',
    // Guests may browse Home, Tournament, Games, Market, Profile, Online,
    // Leaderboard, and Settings freely (spec §7: "View public
    // informational screens", "Preview game descriptions", "View public
    // leaderboard previews") — only the *actions* within those screens
    // (starting a game, joining a room, saving a favorite team, ...) are
    // gated, via AuthGate at the point of that action, not by blocking
    // the route entirely.
    GuestSession() => null,
    AuthenticatedSession() => _redirectAuthenticated(ref, session, location),
  };
}

Future<String?> _redirectAuthenticated(
  Ref ref,
  AuthenticatedSession session,
  String location,
) async {
  final onboardingRepository = ref.read(onboardingRepositoryProvider);

  if (session.requiresProfileCompletion) {
    final completed = await onboardingRepository
        .hasCompletedProfileAfterSocialSignIn();
    if (!completed) {
      return location == '/complete-profile' ? null : '/complete-profile';
    }
  }

  if (await _needsTutorial(onboardingRepository)) {
    return location == '/tutorial' ? null : '/tutorial';
  }

  const postOnboardingRoutes = {
    '/splash',
    '/welcome',
    '/register',
    '/sign-in',
    '/forgot-password',
    '/complete-profile',
    '/tutorial',
  };
  return postOnboardingRoutes.contains(location) ? '/home' : null;
}

/// `true` if this device hasn't seen the *current* tutorial content
/// version yet (spec: show once per new account, and again exactly once
/// if the tutorial's own content changes — never on every app open, and
/// never just because the app shipped a new build with no tutorial
/// changes). See `kCurrentTutorialVersion`'s doc comment.
///
/// If the stored progress is `isFinished` from an *older* version, it is
/// reset first so `TutorialController` starts fresh at step 0 instead of
/// treating stale completed/skipped progress as already done.
Future<bool> _needsTutorial(OnboardingRepository onboardingRepository) async {
  final lastSeenVersion = await onboardingRepository
      .getLastSeenTutorialVersion();
  if (lastSeenVersion != null && lastSeenVersion >= kCurrentTutorialVersion) {
    return false;
  }

  final progress = await onboardingRepository.getTutorialProgress();
  if (progress.isFinished) {
    await onboardingRepository.resetTutorial();
  }
  return true;
}

final class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref
      ..listen(authSessionProvider, (_, _) => notifyListeners())
      ..listen(localeControllerProvider, (_, _) => notifyListeners())
      ..listen(tutorialControllerProvider, (_, _) => notifyListeners());
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    debugLogDiagnostics: kDebugMode,
    refreshListenable: _RouterRefreshNotifier(ref),
    redirect: (context, state) => _redirect(ref, state),
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/welcome',
        // Forced light regardless of the app's theme-mode setting —
        // GameBackground (this screen's decoration) is light-only by
        // design; see `LightThemeScope`'s doc comment.
        builder: (context, state) => LightThemeScope(
          child: WelcomeScreen(
            // Navigate explicitly after the session change completes
            // rather than relying solely on refreshListenable: a
            // same-value async result doesn't always fire a rebuild in
            // time for the redirect to pick it up on the very next frame
            // (caught via a real browser run — see docs/testing.md).
            onContinueAsGuest: () async {
              await ref.read(authRepositoryProvider).continueAsGuest();
              if (context.mounted) context.go('/home');
            },
            onSignIn: () => context.push('/sign-in'),
            onRegister: () => context.push('/register'),
          ),
        ),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => LightThemeScope(
          child: RegisterScreen(onRegistered: () => context.go('/home')),
        ),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => LightThemeScope(
          child: LoginScreen(onSignedIn: () => context.go('/home')),
        ),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/complete-profile',
        builder: (context, state) =>
            CompleteProfileScreen(onCompleted: () => context.go('/home')),
      ),
      // Not part of the mandatory onboarding sequence anymore — reachable
      // on demand from Profile's "Change" action next to favorite team.
      // The route path is unchanged (still under `/onboarding/...`) to
      // avoid an unrelated rename; what changed is that nothing redirects
      // here automatically after registration.
      GoRoute(
        path: '/onboarding/favorite-team',
        builder: (context, state) =>
            FavoriteTeamScreen(onDone: () => context.go('/home')),
      ),
      GoRoute(
        path: '/tutorial',
        builder: (context, state) =>
            TutorialScreen(onFinished: () => context.go('/home')),
      ),
      // The 5 bottom-nav tabs, in the exact order `AppShell` renders them:
      // Home, Tournament, Games, Market, Profile. Online and Leaderboard
      // are no longer bottom-nav tabs (spec: "Çevrimiçi sekmesini alt
      // menüden kaldır" — the full replacement 5-tab list has no room for
      // Leaderboard either) but stay reachable as standalone routes below,
      // same as `/settings` — removed from the tab bar, not deleted.
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/tournament',
            builder: (context, state) => const TournamentScreen(),
          ),
          GoRoute(
            path: '/games',
            builder: (context, state) => const GameCatalogueScreen(),
          ),
          GoRoute(
            path: '/market',
            builder: (context, state) => const MarketScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/online',
        builder: (context, state) => ComingSoonRoute(
          titleBuilder: (l10n) => l10n.navOnline,
          descriptionBuilder: (l10n) => l10n.commonComingSoon,
          icon: Icons.bolt_outlined,
        ),
      ),
      GoRoute(
        path: '/leaderboard',
        builder: (context, state) => ComingSoonRoute(
          titleBuilder: (l10n) => l10n.navLeaderboard,
          descriptionBuilder: (l10n) => l10n.commonComingSoon,
          icon: Icons.leaderboard_outlined,
        ),
      ),
      GoRoute(
        path: '/games/transfer-detective',
        builder: (context, state) =>
            TransferDetectiveScreen(args: state.extra as PracticeGameArgs?),
      ),
      GoRoute(
        path: '/games/one-club-players',
        builder: (context, state) =>
            OneClubPlayersScreen(args: state.extra as PracticeGameArgs?),
      ),
      GoRoute(
        path: '/games/career-breakpoint',
        builder: (context, state) =>
            CareerBreakpointScreen(args: state.extra as PracticeGameArgs?),
      ),
      GoRoute(
        path: '/games/team-intersection',
        builder: (context, state) =>
            TeamIntersectionScreen(args: state.extra as PracticeGameArgs?),
      ),
      GoRoute(
        path: '/games/guess-player',
        builder: (context, state) =>
            GuessPlayerScreen(args: state.extra as PracticeGameArgs?),
      ),
      GoRoute(
        path: '/games/missing-club',
        builder: (context, state) =>
            MissingClubScreen(args: state.extra as PracticeGameArgs?),
      ),
      GoRoute(
        path: '/games/career-route',
        builder: (context, state) => ComingSoonRoute(
          titleBuilder: (l10n) => l10n.gameCareerRouteTitle,
          descriptionBuilder: (l10n) => l10n.gameCareerRouteDescription,
          icon: Icons.alt_route_outlined,
        ),
      ),
      GoRoute(
        path: '/games/know-the-value',
        builder: (context, state) => ComingSoonRoute(
          titleBuilder: (l10n) => l10n.gameKnowTheValueTitle,
          descriptionBuilder: (l10n) => l10n.gameKnowTheValueDescription,
          icon: Icons.attach_money_outlined,
        ),
      ),
      GoRoute(
        path: '/games/market-turbulence',
        builder: (context, state) => ComingSoonRoute(
          titleBuilder: (l10n) => l10n.gameMarketTurbulenceTitle,
          descriptionBuilder: (l10n) => l10n.gameMarketTurbulenceDescription,
          icon: Icons.show_chart_outlined,
        ),
      ),
      GoRoute(
        path: '/games/formation-master',
        builder: (context, state) => ComingSoonRoute(
          titleBuilder: (l10n) => l10n.gameFormationMasterTitle,
          descriptionBuilder: (l10n) => l10n.gameFormationMasterDescription,
          icon: Icons.grid_view_outlined,
        ),
      ),
      GoRoute(
        path: '/matches/lobby',
        builder: (context, state) =>
            MatchLobbyScreen(args: state.extra! as MatchLobbyArgs),
      ),
    ],
  );
});
