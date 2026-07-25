import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';

import '../../../../app/providers/core_providers.dart';

/// What the user picked when a match couldn't start because the selected
/// mode's energy cost exceeds their balance — `null` means the sheet was
/// dismissed without a choice.
enum InsufficientEnergyChoice { watchAd, market }

/// Shown instead of starting a match when the resolved energy balance is
/// below the selected mode's cost (spec: match must NOT start; offer Watch
/// Ad / Go to Market / Cancel instead). Shared by every "start a match"
/// entry point — originally `DailyGameSection`'s own private widget, now
/// also used by the game catalogue's Online mode — so both stay identical
/// rather than drifting apart.
Future<InsufficientEnergyChoice?> showInsufficientEnergySheet({
  required BuildContext context,
  required int available,
  required int required,
}) {
  return showAppBottomSheet<InsufficientEnergyChoice>(
    context: context,
    builder: (context) =>
        _InsufficientEnergySheet(available: available, required: required),
  );
}

class _InsufficientEnergySheet extends ConsumerWidget {
  const _InsufficientEnergySheet({
    required this.available,
    required this.required,
  });

  final int available;
  final int required;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final rewardAmount = ref
        .watch(energyEconomyConfigProvider)
        .rewardedAdEnergyAmount;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.homeInsufficientEnergyTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.homeInsufficientEnergyBody(required, available),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: l10n.homeInsufficientEnergyWatchAd(rewardAmount),
            onPressed: () =>
                Navigator.of(context).pop(InsufficientEnergyChoice.watchAd),
          ),
          const SizedBox(height: AppSpacing.sm),
          SecondaryButton(
            label: l10n.homeInsufficientEnergyGoToMarket,
            onPressed: () =>
                Navigator.of(context).pop(InsufficientEnergyChoice.market),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextActionButton(
            label: l10n.commonCancel,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
