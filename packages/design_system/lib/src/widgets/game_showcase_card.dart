import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_shadows.dart';
import '../tokens/app_spacing.dart';

/// A decorative mini-game tile used to compose a layered "this is a game
/// platform" showcase (e.g. behind the welcome screen's headline). Not
/// tappable — for an interactive catalogue entry, use `GameCard` instead.
class GameShowcaseCard extends StatelessWidget {
  const GameShowcaseCard({
    required this.number,
    this.title,
    this.icon = Icons.sports_soccer_outlined,
    this.emphasized = false,
    this.width = 148,
    this.height = 186,
    super.key,
  });

  final String number;
  final String? title;
  final IconData icon;
  final bool emphasized;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: emphasized ? AppColors.surface : AppColors.surfaceMint,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: emphasized ? AppShadows.medium : AppShadows.low,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                number,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: AppColors.textSecondary,
                ),
              ),
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 15, color: AppColors.primaryGreenDark),
              ),
            ],
          ),
          const Spacer(),
          if (title != null)
            Text(
              title!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                height: 1.15,
                color: AppColors.textPrimary,
              ),
            ),
        ],
      ),
    );
  }
}
