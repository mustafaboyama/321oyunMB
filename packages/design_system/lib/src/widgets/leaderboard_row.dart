import 'package:flutter/material.dart';

import '../tokens/app_spacing.dart';
import 'avatar.dart';

class LeaderboardRow extends StatelessWidget {
  const LeaderboardRow({
    required this.rank,
    required this.displayName,
    required this.avatarSeed,
    required this.scoreLabel,
    this.isCurrentUser = false,
    super.key,
  });

  final int rank;
  final String displayName;
  final String avatarSeed;
  final String scoreLabel;
  final bool isCurrentUser;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: isCurrentUser
            ? theme.colorScheme.primary.withValues(alpha: 0.08)
            : null,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              '$rank',
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Avatar(displayName: displayName, seed: avatarSeed, size: 32),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              displayName,
              style: theme.textTheme.bodyLarge,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(scoreLabel, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}
