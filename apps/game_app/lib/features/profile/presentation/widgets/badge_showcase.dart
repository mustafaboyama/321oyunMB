import 'package:achievement_domain/achievement_domain.dart';
import 'package:design_system/design_system.dart';
// Flutter's own Material `Badge` widget is unused in this file — hidden
// so `achievement_domain`'s `Badge` entity (a catalog item, not a
// widget) can be referenced unambiguously.
import 'package:flutter/material.dart' hide Badge;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:shared_models/shared_models.dart';

import '../../../../app/providers/achievement_providers.dart';
import '../../../../app/providers/core_providers.dart';
import '../../badge_catalog.dart';

/// A sentinel [_BadgePickerSheet] pops to mean "clear this slot" — distinct
/// from `null` (which means the sheet was dismissed with no change).
const String _clearSlotChoice = '__clear_badge_slot__';

/// Wraps [child] (the profile header) with 6 badge-showcase slots: 3 left
/// / 3 right flanking it on a wide viewport, or a 3+3 grid stacked below
/// it on a narrow one — spec: "Küçük ekranlarda profilin iki yanında yer
/// kalmazsa rozetleri profil kartının altında 3+3 düzeninde göster."
class BadgeShowcase extends ConsumerWidget {
  const BadgeShowcase({required this.userId, required this.child, super.key});

  final InternalId userId;
  final Widget child;

  static const double _wideBreakpoint = 560;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final showcaseAsync = ref.watch(badgeShowcaseProvider);
    final awardsAsync = ref.watch(badgeAwardsProvider);
    final catalogAsync = ref.watch(allBadgesProvider);

    if (showcaseAsync.isLoading ||
        awardsAsync.isLoading ||
        catalogAsync.isLoading) {
      return _withBadgesSection(child, const LoadingStateView());
    }
    if (showcaseAsync.hasError ||
        awardsAsync.hasError ||
        catalogAsync.hasError) {
      return _withBadgesSection(
        child,
        ErrorStateView(message: l10n.errorUnknown),
      );
    }

    final slots =
        showcaseAsync.value ?? const [null, null, null, null, null, null];
    final catalog = catalogAsync.value ?? const <Badge>[];
    final earnedIds = (awardsAsync.value ?? const <BadgeAward>[])
        .map((a) => a.badgeId)
        .toSet();

    Badge? badgeFor(String? id) {
      if (id == null) return null;
      for (final badge in catalog) {
        if (badge.id == id) return badge;
      }
      return null;
    }

    Widget slot(int index) => _BadgeSlot(
      badge: badgeFor(slots[index]),
      l10n: l10n,
      onTap: () => _openPicker(context, ref, index, slots, earnedIds, catalog),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= _wideBreakpoint) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _slotColumn([slot(0), slot(1), slot(2)]),
              Expanded(child: child),
              _slotColumn([slot(3), slot(4), slot(5)]),
            ],
          );
        }
        return Column(
          children: [
            child,
            const SizedBox(height: AppSpacing.md),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: List.generate(6, slot),
            ),
          ],
        );
      },
    );
  }

  Widget _withBadgesSection(Widget header, Widget badgesArea) => Column(
    children: [
      header,
      const SizedBox(height: AppSpacing.md),
      badgesArea,
    ],
  );

  Widget _slotColumn(List<Widget> slots) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < slots.length; i++) ...[
        if (i > 0) const SizedBox(height: AppSpacing.sm),
        slots[i],
      ],
    ],
  );

  Future<void> _openPicker(
    BuildContext context,
    WidgetRef ref,
    int index,
    List<String?> currentSlots,
    Set<String> earnedIds,
    List<Badge> catalog,
  ) async {
    final currentBadgeId = currentSlots[index];
    final placedElsewhere = <String>{
      for (var i = 0; i < currentSlots.length; i++)
        if (i != index && currentSlots[i] != null) currentSlots[i]!,
    };
    final selectableIds = earnedIds.difference(placedElsewhere);

    final result = await showAppBottomSheet<String>(
      context: context,
      builder: (context) => _BadgePickerSheet(
        catalog: catalog,
        selectableIds: selectableIds,
        currentBadgeId: currentBadgeId,
      ),
    );
    if (result == null) return;

    final updated = List<String?>.of(currentSlots);
    updated[index] = result == _clearSlotChoice ? null : result;
    await ref
        .read(achievementRepositoryProvider)
        .setBadgeShowcase(userId: userId.value, badgeIds: updated);
    ref.invalidate(badgeShowcaseProvider);
  }
}

class _BadgeSlot extends StatelessWidget {
  const _BadgeSlot({
    required this.badge,
    required this.l10n,
    required this.onTap,
  });

  final Badge? badge;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: badge == null
          ? l10n.profileBadgeEmptySlot
          : badgeCatalogName(l10n, badge!.id),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: badge != null
                ? AppColors.primaryGreen.withValues(alpha: 0.16)
                : AppColors.surfaceMint,
            border: Border.all(
              color: badge != null
                  ? AppColors.primaryGreenDark
                  : AppColors.border,
            ),
          ),
          child: Icon(
            badge != null ? Icons.military_tech : Icons.add,
            color: badge != null
                ? AppColors.primaryGreenDark
                : AppColors.disabled,
            size: 24,
          ),
        ),
      ),
    );
  }
}

class _BadgePickerSheet extends StatelessWidget {
  const _BadgePickerSheet({
    required this.catalog,
    required this.selectableIds,
    required this.currentBadgeId,
  });

  final List<Badge> catalog;
  final Set<String> selectableIds;
  final String? currentBadgeId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final available = catalog
        .where((b) => selectableIds.contains(b.id) || b.id == currentBadgeId)
        .toList();

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.profileBadgeChooseSheetTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          if (available.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text(
                l10n.profileBadgeNoneEarnedYet,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          else
            ...available.map(
              (badge) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.military_tech,
                  color: AppColors.primaryGreenDark,
                ),
                title: Text(badgeCatalogName(l10n, badge.id)),
                onTap: () => Navigator.of(context).pop(badge.id),
              ),
            ),
          if (currentBadgeId != null)
            TextActionButton(
              label: l10n.commonRemove,
              onPressed: () => Navigator.of(context).pop(_clearSlotChoice),
            ),
        ],
      ),
    );
  }
}
