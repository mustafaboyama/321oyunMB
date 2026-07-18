import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';

import '../../../../../app/providers/core_providers.dart';
import '../controllers/transfer_detective_controller.dart';

class TransferDetectiveScreen extends ConsumerWidget {
  const TransferDetectiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final stateAsync = ref.watch(transferDetectiveControllerProvider);
    final controller = ref.read(transferDetectiveControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.gameTransferDetectiveTitle)),
      body: SafeArea(
        child: ResponsivePageContainer(
          maxWidth: 560,
          child: stateAsync.when(
            loading: () => const LoadingStateView(),
            error: (error, stackTrace) =>
                ErrorStateView(message: l10n.errorUnknown),
            data: (state) {
              final matchId = 'local-${state.question.player.internalId}';
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: [
                    Text(
                      state.question.player.fullName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.gameTransferDetectiveDescription,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Expanded(
                      child: ReorderableListView.builder(
                        itemCount: state.currentOrder.length,
                        onReorderItem: controller.reorder,
                        itemBuilder: (context, index) {
                          final teamId = state.currentOrder[index];
                          final team = state.teamsById[teamId];
                          return AppCard(
                            key: ValueKey(teamId),
                            child: Row(
                              children: [
                                Text(
                                  '${index + 1}',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.titleMedium,
                                ),
                                const SizedBox(width: AppSpacing.md),
                                TeamCrestPlaceholder(
                                  teamName: team?.name ?? teamId,
                                  teamId: teamId,
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(child: Text(team?.name ?? teamId)),
                                const Icon(Icons.drag_handle),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (state.isSubmitted) ...[
                      Text(
                        '${state.result!.points} / ${state.result!.maxPoints}',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      PrimaryButton(
                        label: l10n.tutorialReplay,
                        onPressed: () {
                          ref
                              .read(analyticsServiceProvider)
                              .track(
                                AnalyticsEvent.gameStarted(
                                  gameId: 'transfer_detective',
                                  matchId: matchId,
                                ),
                              );
                          controller.playAgain();
                        },
                      ),
                    ] else
                      PrimaryButton(
                        label: l10n.commonDone,
                        onPressed: () {
                          controller.submit();
                          final result = ref
                              .read(transferDetectiveControllerProvider)
                              .value
                              ?.result;
                          ref
                              .read(analyticsServiceProvider)
                              .track(
                                AnalyticsEvent.gameCompleted(
                                  gameId: 'transfer_detective',
                                  matchId: matchId,
                                  score: result?.points ?? 0,
                                ),
                              );
                        },
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
