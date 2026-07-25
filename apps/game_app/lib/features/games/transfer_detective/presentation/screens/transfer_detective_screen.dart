import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_engine/game_engine.dart';
import 'package:localization/localization.dart';

import '../../../../../app/providers/core_providers.dart';
import '../../../common/hot_seat_session.dart';
import '../../../common/practice_game_args.dart';
import '../../../common/presentation/widgets/hot_seat_overlays.dart';
import '../controllers/transfer_detective_controller.dart';

class TransferDetectiveScreen extends ConsumerStatefulWidget {
  const TransferDetectiveScreen({this.args, super.key});

  final PracticeGameArgs? args;

  @override
  ConsumerState<TransferDetectiveScreen> createState() =>
      _TransferDetectiveScreenState();
}

class _TransferDetectiveScreenState
    extends ConsumerState<TransferDetectiveScreen> {
  // See `one_club_players_screen.dart`'s identical field — shown once per
  // screen visit. This game has no time limit, so unlike that screen
  // there is no ticking countdown to gate behind `onFinished`.
  bool _showStartCountdown = true;

  // Non-null only when launched from the catalogue's "Same Phone (2
  // Players)" mode picker choice — see `PracticeGameArgs`.
  HotSeatSession? _hotSeat;

  @override
  void initState() {
    super.initState();
    if (widget.args?.mode == PracticeMode.hotSeat) {
      final session = HotSeatSession.start();
      _hotSeat = session;
      // The controller's own `build()` already generated a (differently
      // seeded) first question before this widget mounted — regenerate it
      // from the session's seed so Player 1 sees the question the session
      // actually tracks. Deferred to after the first frame (mutating a
      // provider during `initState` is unsafe); invisible to the user
      // either way since `StartCountdownOverlay` covers the screen for
      // the first few seconds regardless.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref
              .read(transferDetectiveControllerProvider.notifier)
              .restartWithSeed(session.roundSeed);
        }
      });
    }
  }

  void _recordHotSeatAnswer(ScoreResult? result) {
    final hotSeat = _hotSeat;
    if (hotSeat == null || result == null) return;
    setState(() {
      _hotSeat = hotSeat.phase == HotSeatPhase.playerTwoTurn
          ? hotSeat.afterSecondPlayerAnswer(result)
          : hotSeat.afterFirstPlayerAnswer(result);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stateAsync = ref.watch(transferDetectiveControllerProvider);
    final controller = ref.read(transferDetectiveControllerProvider.notifier);
    final hotSeat = _hotSeat;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.gameTransferDetectiveTitle),
        bottom: hotSeat != null && !hotSeat.isMatchComplete
            ? HotSeatTurnBanner(session: hotSeat)
            : null,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            ResponsivePageContainer(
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
                            label: l10n.gamePlayAgain,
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
                              _recordHotSeatAnswer(result);
                            },
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            if (_showStartCountdown)
              StartCountdownOverlay(
                goLabel: l10n.startCountdownGo,
                onFinished: () => setState(() => _showStartCountdown = false),
              ),
            if (hotSeat != null && hotSeat.phase == HotSeatPhase.handoff)
              HotSeatHandoffOverlay(
                onReady: () {
                  controller.restartWithSeed(hotSeat.roundSeed);
                  setState(() => _hotSeat = hotSeat.beginSecondPlayerTurn());
                },
              ),
            if (hotSeat != null && hotSeat.phase == HotSeatPhase.roundReveal)
              HotSeatRoundRevealOverlay(
                session: hotSeat,
                onContinue: () {
                  final next = hotSeat.continueAfterReveal();
                  setState(() => _hotSeat = next);
                  if (!next.isMatchComplete) {
                    controller.restartWithSeed(next.roundSeed);
                  }
                },
              ),
            if (hotSeat != null && hotSeat.isMatchComplete)
              HotSeatMatchResultOverlay(
                session: hotSeat,
                onPlayAgain: () {
                  final fresh = HotSeatSession.start();
                  setState(() => _hotSeat = fresh);
                  controller.restartWithSeed(fresh.roundSeed);
                },
                onExit: () => Navigator.of(context).pop(),
              ),
          ],
        ),
      ),
    );
  }
}
