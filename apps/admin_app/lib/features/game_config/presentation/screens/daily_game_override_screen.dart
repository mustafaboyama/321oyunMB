import 'package:daily_game_domain/daily_game_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/admin_providers.dart';
import '../../domain/game_catalog_reference.dart';

/// Lets an admin with `AdminPermission.manageGameConfig` (enforced by
/// `admin_router.dart`'s route guard, not re-checked here — same
/// UI-convenience-only pattern as every other admin screen) view and set
/// a manual Günün Oyunu override for a chosen date, which takes
/// precedence over the automatic rotation the moment it's set (spec
/// §7: "Yönetici manuel oyun seçtiğinde bu seçim otomatik algoritmanın
/// önüne geçer").
class DailyGameOverrideScreen extends ConsumerStatefulWidget {
  const DailyGameOverrideScreen({super.key});

  @override
  ConsumerState<DailyGameOverrideScreen> createState() =>
      _DailyGameOverrideScreenState();
}

class _DailyGameOverrideScreenState
    extends ConsumerState<DailyGameOverrideScreen> {
  DateTime _selectedDate = istanbulDateOnly(DateTime.now());
  String? _selectedGameId;
  bool _isLoading = true;
  bool _isSaving = false;
  DailyGameSelection? _resolved;
  DailyGameSelection? _manualOverride;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final repository = ref.read(dailyGameRepositoryProvider);
    final activeIds = gameCatalogReference
        .where((g) => g.isActive)
        .map((g) => g.id)
        .toList();
    final resolved = await repository.getDailyGame(
      activeGameIdsInOrder: activeIds,
      date: _selectedDate,
    );
    final override = await repository.getManualOverride(_selectedDate);
    if (!mounted) return;
    setState(() {
      _resolved = resolved;
      _manualOverride = override;
      _selectedGameId = override?.gameId ?? resolved?.gameId;
      _isLoading = false;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      // Spec: "Mümkünse bugünün yanında ileri bir tarih için de seçim
      // planlanabilsin" — today and any future date, not the past.
      firstDate: istanbulDateOnly(DateTime.now()),
      lastDate: istanbulDateOnly(DateTime.now()).add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() => _selectedDate = istanbulDateOnly(picked));
    await _load();
  }

  Future<void> _setOverride() async {
    final gameId = _selectedGameId;
    if (gameId == null) return;
    final admin = ref.read(adminAuthControllerProvider);
    if (admin is! AdminSignedIn) return;

    setState(() => _isSaving = true);
    try {
      await ref
          .read(dailyGameRepositoryProvider)
          .setManualDailyGame(
            date: _selectedDate,
            gameId: gameId,
            createdBy: admin.user.username,
          );
      await _load();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _clearOverride() async {
    setState(() => _isSaving = true);
    try {
      await ref
          .read(dailyGameRepositoryProvider)
          .clearManualDailyGame(_selectedDate);
      await _load();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Game Configuration')),
      body: ResponsivePageContainer(
        maxWidth: 640,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: _isLoading
              ? const LoadingStateView()
              : ListView(
                  children: [
                    _DateRow(date: _selectedDate, onPickDate: _pickDate),
                    const SizedBox(height: AppSpacing.md),
                    _ResolvedSelectionCard(
                      resolved: _resolved,
                      manualOverride: _manualOverride,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Set manual Günün Oyunu for this date',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedGameId,
                      items: [
                        for (final game in gameCatalogReference.where(
                          (g) => g.isActive,
                        ))
                          DropdownMenuItem(
                            value: game.id,
                            child: Text(game.label),
                          ),
                      ],
                      onChanged: (value) =>
                          setState(() => _selectedGameId = value),
                      decoration: const InputDecoration(
                        labelText: 'Game',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: PrimaryButton(
                            label: 'Set as Günün Oyunu',
                            isLoading: _isSaving,
                            onPressed: _selectedGameId == null
                                ? null
                                : _setOverride,
                          ),
                        ),
                        if (_manualOverride != null) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: SecondaryButton(
                              label: 'Clear override',
                              onPressed: _isSaving ? null : _clearOverride,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  const _DateRow({required this.date, required this.onPickDate});

  final DateTime date;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    final label =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
    return Row(
      children: [
        Icon(
          Icons.event_outlined,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            'Date: $label (Europe/Istanbul)',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        TextButton(onPressed: onPickDate, child: const Text('Change date')),
      ],
    );
  }
}

class _ResolvedSelectionCard extends StatelessWidget {
  const _ResolvedSelectionCard({
    required this.resolved,
    required this.manualOverride,
  });

  final DailyGameSelection? resolved;
  final DailyGameSelection? manualOverride;

  @override
  Widget build(BuildContext context) {
    final resolvedSelection = resolved;
    if (resolvedSelection == null) {
      return const AppCard(
        child: Text('No active game is available to resolve for this date.'),
      );
    }

    final game = gameCatalogReference.where(
      (g) => g.id == resolvedSelection.gameId,
    );
    final label = game.isEmpty ? resolvedSelection.gameId : game.first.label;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Currently resolves to: ',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              Flexible(
                child: Text(
                  label,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          AppBadge(
            label: resolvedSelection.source == DailyGameSource.manual
                ? 'Manual override'
                : 'Automatic rotation',
            tone: resolvedSelection.source == DailyGameSource.manual
                ? AppBadgeTone.info
                : AppBadgeTone.success,
          ),
          if (manualOverride?.createdBy != null) ...[
            const SizedBox(height: 4),
            Text(
              'Set by ${manualOverride!.createdBy}',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ],
      ),
    );
  }
}
