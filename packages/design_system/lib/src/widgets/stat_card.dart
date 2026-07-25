import 'package:flutter/material.dart';

import '../tokens/app_spacing.dart';
import 'cards.dart';

class StatCard extends StatelessWidget {
  const StatCard({
    required this.label,
    required this.value,
    this.icon,
    super.key,
  });

  final String label;
  final String value;
  final IconData? icon;

  /// The height a fixed-extent grid must give a [StatCard] (without an
  /// [icon]) so a 1-line value and a 2-line label never overflow, even
  /// with an enlarged accessibility text scale. A width-driven
  /// `childAspectRatio` is the wrong tool here: this content's height
  /// doesn't shrink with column width (both texts are already capped by
  /// `maxLines`), so callers should size the grid's main axis from this
  /// constant instead of guessing a ratio.
  static const double preferredHeight = 112;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      // Compact tiles sit 3-up in a grid; the default card padding leaves
      // too little height for a 2-line label once translations run long
      // ("Galibiyet oranı", "Mağlubiyet"), so this uses a tighter inset
      // than full-size cards.
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: theme.colorScheme.primary),
            const SizedBox(height: AppSpacing.xs),
          ],
          Text(
            value,
            style: theme.textTheme.headlineMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelSmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
