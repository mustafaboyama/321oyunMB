import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:localization/localization.dart';

import '../../hot_seat_session.dart';
import '../../practice_game_args.dart';

/// The catalogue's single mode-choice point — Single Player / same-device
/// Multiplayer / Online — shown before any navigation happens, so every
/// path (including Online, which routes to `/matches/lobby` instead of the
/// game's own route) starts from the same decision (see
/// `game_catalogue_screen.dart`).
Future<PracticeMode?> showPracticeModeSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showAppBottomSheet<PracticeMode>(
    context: context,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.practiceModeSheetTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            _PracticeModeTile(
              icon: Icons.person_outline,
              title: l10n.practiceModeSingleTitle,
              subtitle: l10n.practiceModeSingleSubtitle,
              onTap: () => Navigator.of(context).pop(PracticeMode.single),
            ),
            const SizedBox(height: AppSpacing.sm),
            _PracticeModeTile(
              icon: Icons.people_alt_outlined,
              title: l10n.practiceModeHotSeatTitle,
              subtitle: l10n.practiceModeHotSeatSubtitle(hotSeatRoundsPerMatch),
              onTap: () => Navigator.of(context).pop(PracticeMode.hotSeat),
            ),
            const SizedBox(height: AppSpacing.sm),
            _PracticeModeTile(
              icon: Icons.public_outlined,
              title: l10n.practiceModeOnlineTitle,
              subtitle: l10n.practiceModeOnlineSubtitle,
              onTap: () => Navigator.of(context).pop(PracticeMode.online),
            ),
          ],
        ),
      ),
    ),
  );
}

class _PracticeModeTile extends StatelessWidget {
  const _PracticeModeTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryGreenDark),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
