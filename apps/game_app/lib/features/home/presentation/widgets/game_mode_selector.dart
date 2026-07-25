import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';

import '../../../../app/providers/core_providers.dart';
import '../../../../app/providers/energy_providers.dart';
import '../../../../app/widget_keys.dart';

/// Compact Unranked/Ranked toggle between the Daily Game hero card and
/// the "Hemen Oyna" button (spec: default Unranked, remembers the last
/// choice — see [MatchModeSelectionController]). Each segment shows its
/// energy cost so the choice is legible without opening Market.
class GameModeSelector extends ConsumerWidget {
  const GameModeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected =
        ref.watch(matchModeSelectionControllerProvider).value ??
        MatchMode.unranked;
    final config = ref.watch(energyEconomyConfigProvider);

    return Container(
      key: homeModeSelectorKey,
      height: 40,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceMint,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeSegment(
              label: l10n.homeModeUnranked,
              cost: config.unrankedMatchCost,
              isSelected: selected == MatchMode.unranked,
              onTap: () => ref
                  .read(matchModeSelectionControllerProvider.notifier)
                  .select(MatchMode.unranked),
            ),
          ),
          Expanded(
            child: _ModeSegment(
              label: l10n.homeModeRanked,
              cost: config.rankedMatchCost,
              isSelected: selected == MatchMode.ranked,
              onTap: () => ref
                  .read(matchModeSelectionControllerProvider.notifier)
                  .select(MatchMode.ranked),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeSegment extends StatelessWidget {
  const _ModeSegment({
    required this.label,
    required this.cost,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final int cost;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isSelected ? AppColors.surface : AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.bolt_rounded,
              size: 13,
              color: isSelected ? AppColors.surface : AppColors.warning,
            ),
            Text(
              '$cost',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: isSelected ? AppColors.surface : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
