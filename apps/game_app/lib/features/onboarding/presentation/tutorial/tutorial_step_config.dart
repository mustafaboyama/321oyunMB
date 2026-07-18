import 'package:flutter/material.dart';
import 'package:localization/localization.dart';

/// The 10 tutorial steps (spec §17) as data, not scattered across
/// widgets — [tutorialSteps] drives which icon/preview each step shows;
/// [tutorialStepTitle]/[tutorialStepBody] centralize the one place that
/// maps a step index to its localized text (Dart's generated
/// `AppLocalizations` exposes typed getters, not a dynamic key lookup, so
/// this switch is the smallest possible indirection rather than a
/// per-widget `if`/`switch`).
final class TutorialStepDefinition {
  const TutorialStepDefinition({
    required this.icon,
    required this.isPreviewOnly,
  });

  final IconData icon;

  /// `true` for steps that reference a not-yet-built feature (online
  /// challenges) — the screen renders those as an explicit "preview" so
  /// the tutorial never implies a feature is finished when it isn't.
  final bool isPreviewOnly;
}

const List<TutorialStepDefinition> tutorialSteps = [
  TutorialStepDefinition(icon: Icons.sports_soccer, isPreviewOnly: false),
  TutorialStepDefinition(icon: Icons.touch_app_outlined, isPreviewOnly: false),
  TutorialStepDefinition(icon: Icons.person_outline, isPreviewOnly: false),
  TutorialStepDefinition(icon: Icons.bolt_outlined, isPreviewOnly: true),
  TutorialStepDefinition(icon: Icons.badge_outlined, isPreviewOnly: false),
  TutorialStepDefinition(icon: Icons.group_outlined, isPreviewOnly: true),
  TutorialStepDefinition(icon: Icons.leaderboard_outlined, isPreviewOnly: true),
  TutorialStepDefinition(
    icon: Icons.military_tech_outlined,
    isPreviewOnly: true,
  ),
  TutorialStepDefinition(
    icon: Icons.notifications_outlined,
    isPreviewOnly: true,
  ),
  TutorialStepDefinition(icon: Icons.settings_outlined, isPreviewOnly: false),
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
