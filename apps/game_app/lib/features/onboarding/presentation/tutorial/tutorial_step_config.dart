import 'package:flutter/material.dart';
import 'package:localization/localization.dart';

import '../../../../app/router/coming_soon_route.dart';
import '../../../../shell/presentation/widgets/app_shell.dart';
import '../../../games/catalogue/presentation/screens/game_catalogue_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';

/// The 10 tutorial steps (spec §17) as data, not scattered across
/// widgets — [tutorialSteps] drives which real app screen each step shows
/// behind the tutorial card (dimmed, non-interactive) and whether it's a
/// "preview" of a not-yet-built feature; [tutorialStepTitle]/
/// [tutorialStepBody] centralize the one place that maps a step index to
/// its localized text (Dart's generated `AppLocalizations` exposes typed
/// getters, not a dynamic key lookup, so this switch is the smallest
/// possible indirection rather than a per-widget `if`/`switch`).
///
/// [background] always renders a real, currently-shipping screen
/// component — never a static image or a fabricated mockup — wrapped in
/// [AppShell] when the step is describing a bottom-nav tab so the nav bar
/// itself shows the right tab highlighted, exactly as it would look during
/// real navigation. A step whose subject has no dedicated screen yet
/// (friends, achievements, notifications) reuses the closest real screen
/// that already surfaces that concept (see each step's comment below)
/// rather than inventing one.
final class TutorialStepDefinition {
  const TutorialStepDefinition({
    required this.icon,
    required this.isPreviewOnly,
    required this.background,
  });

  final IconData icon;

  /// `true` for steps that reference a not-yet-built feature (online
  /// challenges) — the screen renders those as an explicit "preview" so
  /// the tutorial never implies a feature is finished when it isn't.
  final bool isPreviewOnly;

  final WidgetBuilder background;
}

WidgetBuilder _shellTab(int index, Widget screen) =>
    (context) => AppShell(
      selectedIndexOverride: index,
      interactive: false,
      child: screen,
    );

/// For a preview concept whose route is no longer one of the 5 bottom-nav
/// tabs (Online, Leaderboard — see `app_router.dart`'s doc comment: they
/// moved to standalone routes outside `AppShell`'s `ShellRoute`) — no
/// `AppShell` wrapper here either, matching how that route actually
/// renders in real navigation today (a plain `ComingSoonRoute`, no bottom
/// nav).
WidgetBuilder _standaloneComingSoon({
  required String Function(AppLocalizations) title,
  required IconData icon,
}) =>
    (context) => ComingSoonRoute(
      titleBuilder: title,
      descriptionBuilder: (l10n) => l10n.commonComingSoon,
      icon: icon,
    );

final List<TutorialStepDefinition> tutorialSteps = [
  // 1. Home — "this is your home screen."
  TutorialStepDefinition(
    icon: Icons.sports_soccer,
    isPreviewOnly: false,
    background: _shellTab(0, const HomeScreen(trackViewAnalytics: false)),
  ),
  // 2. Pick a game — the games catalogue's grid of cards.
  TutorialStepDefinition(
    icon: Icons.touch_app_outlined,
    isPreviewOnly: false,
    background: _shellTab(2, const GameCatalogueScreen()),
  ),
  // 3. Play solo — same tab as step 2 (single-player games live there).
  TutorialStepDefinition(
    icon: Icons.person_outline,
    isPreviewOnly: false,
    background: _shellTab(2, const GameCatalogueScreen()),
  ),
  // 4. Online challenges (preview) — the real /online route, which is
  // itself a ComingSoonPlaceholder today; showing that honestly rather
  // than fabricating a finished-looking screen. No longer a bottom-nav
  // tab (see `app_router.dart`), so no `AppShell` wrapper.
  TutorialStepDefinition(
    icon: Icons.bolt_outlined,
    isPreviewOnly: true,
    background: _standaloneComingSoon(
      title: (l10n) => l10n.navOnline,
      icon: Icons.bolt_outlined,
    ),
  ),
  // 5. Your profile — the real profile tab (Player ID lives here).
  TutorialStepDefinition(
    icon: Icons.badge_outlined,
    isPreviewOnly: false,
    background: _shellTab(4, const ProfileScreen(trackViewAnalytics: false)),
  ),
  // 6. Friends (preview) — no dedicated screen exists yet; Profile is
  // the closest real screen (social/identity), so it's reused rather
  // than inventing a friends screen.
  TutorialStepDefinition(
    icon: Icons.group_outlined,
    isPreviewOnly: true,
    background: _shellTab(4, const ProfileScreen(trackViewAnalytics: false)),
  ),
  // 7. Leaderboards (preview) — the real /leaderboard route. No longer a
  // bottom-nav tab (see `app_router.dart`), so no `AppShell` wrapper.
  TutorialStepDefinition(
    icon: Icons.leaderboard_outlined,
    isPreviewOnly: true,
    background: _standaloneComingSoon(
      title: (l10n) => l10n.navLeaderboard,
      icon: Icons.leaderboard_outlined,
    ),
  ),
  // 8. Achievements & badges (preview) — Profile already has a real
  // "Badges" coming-soon section, so it's the accurate backdrop.
  TutorialStepDefinition(
    icon: Icons.military_tech_outlined,
    isPreviewOnly: true,
    background: _shellTab(4, const ProfileScreen(trackViewAnalytics: false)),
  ),
  // 9. Notifications (preview) — no dedicated notifications screen or
  // content exists yet; Home is the closest real, generic app surface.
  TutorialStepDefinition(
    icon: Icons.notifications_outlined,
    isPreviewOnly: true,
    background: _shellTab(0, const HomeScreen(trackViewAnalytics: false)),
  ),
  // 10. Settings — the real settings screen (outside the bottom-nav
  // shell in real navigation too, so no AppShell wrapper here).
  TutorialStepDefinition(
    icon: Icons.settings_outlined,
    isPreviewOnly: false,
    background: (context) => const SettingsScreen(),
  ),
];

String tutorialStepTitle(AppLocalizations l10n, int index) => switch (index) {
  0 => l10n.tutorialStep1Title,
  1 => l10n.tutorialStep2Title,
  2 => l10n.tutorialStep3Title,
  3 => l10n.tutorialStep4Title,
  4 => l10n.tutorialStep5Title,
  5 => l10n.tutorialStep6Title,
  6 => l10n.tutorialStep7Title,
  7 => l10n.tutorialStep8Title,
  8 => l10n.tutorialStep9Title,
  9 => l10n.tutorialStep10Title,
  _ => throw ArgumentError('Invalid tutorial step index: $index'),
};

String tutorialStepBody(AppLocalizations l10n, int index) => switch (index) {
  0 => l10n.tutorialStep1Body,
  1 => l10n.tutorialStep2Body,
  2 => l10n.tutorialStep3Body,
  3 => l10n.tutorialStep4Body,
  4 => l10n.tutorialStep5Body,
  5 => l10n.tutorialStep6Body,
  6 => l10n.tutorialStep7Body,
  7 => l10n.tutorialStep8Body,
  8 => l10n.tutorialStep9Body,
  9 => l10n.tutorialStep10Body,
  _ => throw ArgumentError('Invalid tutorial step index: $index'),
};
