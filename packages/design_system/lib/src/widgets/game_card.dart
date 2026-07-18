import 'package:flutter/material.dart';

import '../tokens/app_spacing.dart';
import 'badge.dart';
import 'cards.dart';

/// A single entry in the game catalogue / home "featured game" sections.
/// [statusLabel] (e.g. "Play now", "Preview") must be supplied by the
/// caller already localized.
class GameCard extends StatelessWidget {
  const GameCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.statusLabel,
    required this.isPlayable,
    this.onTap,
    super.key,
  });

  final String title;
  final String description;
  final IconData icon;
  final String statusLabel;
  final bool isPlayable;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const Spacer(),
              AppBadge(
                label: statusLabel,
                tone: isPlayable ? AppBadgeTone.success : AppBadgeTone.neutral,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(
            description,
            style: theme.textTheme.bodyMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
