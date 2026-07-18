import 'package:auth_domain/auth_domain.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/complete_profile_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/games/career_breakpoint/presentation/screens/career_breakpoint_screen.dart';
import '../../features/games/catalogue/presentation/screens/game_catalogue_screen.dart';
import '../../features/games/one_club_players/presentation/screens/one_club_players_screen.dart';
import '../../features/games/transfer_detective/presentation/screens/transfer_detective_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/onboarding/presentation/screens/favorite_team_screen.dart';
import '../../features/onboarding/presentation/screens/interests_screen.dart';
import '../../features/onboarding/presentation/screens/language_popup_screen.dart';
import '../../features/onboarding/presentation/screens/tutorial_screen.dart';
import '../../features/onboarding/presentation/screens/welcome_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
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

/// The full redirect state machine for spec §6's flow: Splash → language
/// detection → language popup → Welcome → guest/sign-in/register →
/// optional favorite team → optional interests → tutorial → home.
/// Returning users skip already-completed steps; returning guests keep
/// their language and guest state (spec: "Returning guest users should
/// preserve the selected language and guest browsing state").
Future<String?> _redirect(Ref ref, GoRouterState state) async {
  final location = state.matchedLocation;

  final sessionAsync = ref.read(authSessionProvider);
  final localeAsync = ref.read(localeControllerProvider);
  if (!sessionAsync.hasValue || !localeAsync.hasValue) {
    return location == '/splash' ? null : '/splash';
  }

  // Read the repository directly rather than through
  // hasSeenLanguagePopupProvider — that FutureProvider's result is cached
  // and nothing invalidates it when markLanguagePopupSeen() is called, so
  // reading it here would redirect back to /language-popup forever after
  // the user confirms a language (caught via a real browser run — see
  // docs/testing.md).
  final hasSeenLanguagePopup = await ref
      .read(onboardingRepositoryProvider)
      .hasSeenLanguagePopup();
  if (!hasSeenLanguagePopup) {
    return location == '/language-popup' ? null : '/language-popup';
  }
  if (location == '/language-popup' || location == '/splash') {
    return '/welcome';
  }

  final session = sessionAsync.value!;
  return switch (session) {
    UnauthenticatedSession() =>
      _authFlowRoutes.contains(location) ? null : '/welcome',
    // Guests may browse Home, Games, Online, Leaderboard, Profile, and
    // Settings freely (spec §7: "View public informational screens",
    // "Preview game descriptions", "View public leaderboard previews") —
    // only the *actions* within those screens (starting a game, joining a
    // room, saving a favorite team, ...) are gated, via AuthGate at the
    // point of that action, not by blocking the route entirely.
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

  final hasSeenFavoriteTeamPrompt = await onboardingRepository
      .hasSeenFavoriteTeamPrompt();
  if (!hasSeenFavoriteTeamPrompt) {
    return location == '/onboarding/favorite-team'
        ? null
        : '/onboarding/favorite-team';
  }

  final hasSeenInterestsPrompt = await onboardingRepository
      .hasSeenInterestsPrompt();
  if (!hasSeenInterestsPrompt) {
    return location == '/onboarding/interests' ? null : '/onboarding/interests';
  }

  final tutorialProgress = await onboardingRepository.getTutorialProgress();
  if (!tutorialProgress.isFinished) {
    return location == '/tutorial' ? null : '/tutorial';
  }

  const postOnboardingRoutes = {
    '/splash',
    '/language-popup',
    '/welcome',
    '/register',
    '/sign-in',
    '/forgot-password',
    '/complete-profile',
    '/onboarding/favorite-team',
    '/onboarding/interests',
    '/tutorial',
  };
  return postOnboardingRoutes.contains(location) ? '/home' : null;
}

final class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref
      ..listen(authSessionProvider, (_, _) => notifyListeners())
      ..listen(localeControllerProvider, (_, _) => notifyListeners())
      ..listen(hasSeenLanguagePopupProvider, (_, _) => notifyListeners())
      ..listen(hasSeenFavoriteTeamPromptProvider, (_, _) => notifyListeners())
      ..listen(hasSeenInterestsPromptProvider, (_, _) => notifyListeners())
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
        path: '/language-popup',
        builder: (context, state) => const LanguagePopupScreen(),
      ),
      GoRoute(
        path: '/welcome',
        builder: (context, state) => WelcomeScreen(
          // Navigate explicitly after the session change completes rather
          // than relying solely on refreshListenable — see the
          // language-popup fix above for why that reactive path alone
          // isn't reliable enough here.
          onContinueAsGuest: () async {
            await ref.read(authRepositoryProvider).continueAsGuest();
            if (context.mounted) context.go('/home');
          },
          onSignIn: () => context.push('/sign-in'),
          onRegister: () => context.push('/register'),
        ),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) =>
            RegisterScreen(onRegistered: () => context.go('/home')),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) =>
            LoginScreen(onSignedIn: () => context.go('/home')),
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
      GoRoute(
        path: '/onboarding/favorite-team',
        builder: (context, state) =>
            FavoriteTeamScreen(onDone: () => context.go('/home')),
      ),
      GoRoute(
        path: '/onboarding/interests',
        builder: (context, state) =>
            InterestsScreen(onDone: () => context.go('/home')),
      ),
      GoRoute(
        path: '/tutorial',
        builder: (context, state) =>
            TutorialScreen(onFinished: () => context.go('/home')),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/games',
            builder: (context, state) => const GameCatalogueScreen(),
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
        path: '/games/transfer-detective',
        builder: (context, state) => const TransferDetectiveScreen(),
      ),
      GoRoute(
        path: '/games/one-club-players',
        builder: (context, state) => const OneClubPlayersScreen(),
      ),
      GoRoute(
        path: '/games/career-breakpoint',
        builder: (context, state) => const CareerBreakpointScreen(),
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
    ],
  );
});
