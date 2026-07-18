import 'package:flutter/material.dart';

import '../tokens/app_spacing.dart';
import 'badge.dart';

/// Rendered behind every route for a feature that is scaffolded (domain
/// models + repository contracts exist) but not yet built in the UI —
/// clans, tournaments, friends, notifications, etc. Never omit this: a
/// route that silently shows a blank screen looks broken, and a route that
/// shows fabricated data misrepresents the feature as complete (spec §16:
/// "Do not claim a feature is complete when only a placeholder exists").
class ComingSoonPlaceholder extends StatelessWidget {
  const ComingSoonPlaceholder({
    required this.title,
    required this.previewLabel,
    required this.description,
    this.icon = Icons.hourglass_top_outlined,
    super.key,
  });

  final String title;

  /// Localized label such as "Preview" / "Coming soon" — shown as a badge
  /// so this is unmistakably not a finished feature.
  final String previewLabel;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: theme.colorScheme.outline),
            const SizedBox(height: AppSpacing.md),
            AppBadge(label: previewLabel, tone: AppBadgeTone.info),
            const SizedBox(height: AppSpacing.sm),
            Text(
              title,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              description,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
