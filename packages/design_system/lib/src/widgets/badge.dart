import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';

enum AppBadgeTone { neutral, success, warning, info }

class AppBadge extends StatelessWidget {
  const AppBadge({
    required this.label,
    this.tone = AppBadgeTone.neutral,
    super.key,
  });

  final String label;
  final AppBadgeTone tone;

  Color get _background => switch (tone) {
    AppBadgeTone.neutral => AppColors.mist,
    AppBadgeTone.success => AppColors.pitchGreenLight,
    AppBadgeTone.warning => AppColors.amber,
    AppBadgeTone.info => AppColors.blue,
  };

  Color get _foreground => switch (tone) {
    AppBadgeTone.neutral => AppColors.charcoal,
    _ => AppColors.white,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: _foreground),
      ),
    );
  }
}
