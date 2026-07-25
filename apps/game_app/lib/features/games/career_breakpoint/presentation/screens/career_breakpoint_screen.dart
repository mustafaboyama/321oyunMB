import 'dart:async';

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
import '../controllers/career_breakpoint_controller.dart';

const Duration _tickInterval = Duration(milliseconds: 100);

String _statLabel(AppLocalizations l10n, CareerStatType type) => switch (type) {
  CareerStatType.appearances => l10n.careerBreakpointStatAppearances,
  CareerStatType.goals => l10n.careerBreakpointStatGoals,
  CareerStatType.assists => l10n.careerBreakpointStatAssists,
};

class CareerBreakpointScreen extends ConsumerStatefulWidget {
  const CareerBreakpointScreen({this.args, super.key});

  final PracticeGameArgs? args;

  @override
  ConsumerState<CareerBreakpointScreen> createState() =>
      _CareerBreakpointScreenState();
}

class _CareerBreakpointScreenState
    extends ConsumerState<CareerBreakpointScreen> {
  final _guessController = TextEditingController();
  Timer? _timer;
  Duration _remaining = careerBreakpointTimeLimit;

  // See `one_club_players_screen.dart`'s identical field for why this is
  // per-screen-visit, not per-question, and why the first question's
  // timer is started from the overlay's `onFinished` rather than here.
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
      // See `transfer_detective_screen.dart`'s identical comment — makes
      // Player 1's first question match the session's seed.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref
              .read(careerBreakpointControllerProvider.notifier)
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

  void _startTicking() {
    _timer?.cancel();
    setState(() => _remaining = careerBreakpointTimeLimit);
    _timer = Timer.periodic(_tickInterval, (timer) {
      final next = _remaining - _tickInterval;
      if (next <= Duration.zero) {
        timer.cancel();
        setState(() => _remaining = Duration.zero);
        ref.read(careerBreakpointControllerProvider.notifier).timeOut();
        _recordHotSeatAnswer(
          ref.read(careerBreakpointControllerProvider).value?.result,
        );
        return;
      }
      setState(() => _remaining = next);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _guessController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stateAsync = ref.watch(careerBreakpointControllerProvider);
    final controller = ref.read(careerBreakpointControllerProvider.notifier);
    final hotSeat = _hotSeat;

    ref.listen(careerBreakpointControllerProvider, (previous, next) {
      final question = next.value?.question;
      if (question != null &&
          previous?.value?.question.player.internalId !=
              question.player.internalId) {
        if (!_showStartCountdown) _startTicking();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.gameCareerBreakpointTitle),
        bottom: hotSeat != null && !hotSeat.isMatchComplete
            ? HotSeatTurnBanner(session: hotSeat)
            : null,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            ResponsivePageContainer(
              maxWidth: 420,
              child: stateAsync.when(
                loading: () => const LoadingStateView(),
                error: (error, stackTrace) =>
                    ErrorStateView(message: l10n.errorUnknown),
                data: (state) {
                  final matchId = 'local-${state.question.player.internalId}';
                  return Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (!_showStartCountdown && !state.isSubmitted)
                          CircularCountdownRing(
                            remaining: _remaining,
                            total: careerBreakpointTimeLimit,
                          ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          l10n.careerBreakpointPrompt(
                            _statLabel(l10n, state.question.statType),
                            state.question.player.fullName,
                          ),
                          style: Theme.of(context).textTheme.headlineMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        if (state.isSubmitted) ...[
                          Text(
                            '${state.result!.points} / ${state.result!.maxPoints}',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            l10n.careerBreakpointCorrectValue(
                              state.question.correctValue,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          PrimaryButton(
                            label: l10n.gamePlayAgain,
                            onPressed: () {
                              _guessController.clear();
                              ref
                                  .read(analyticsServiceProvider)
                                  .track(
                                    AnalyticsEvent.gameStarted(
                                      gameId: 'career_breakpoint',
                                      matchId: matchId,
                                    ),
                                  );
                              controller.nextQuestion();
                            },
                          ),
                        ] else ...[
                          AppTextField(
                            label: l10n.careerBreakpointGuessLabel,
                            controller: _guessController,
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          PrimaryButton(
                            label: l10n.careerBreakpointSubmit,
                            onPressed: () {
                              _timer?.cancel();
                              final guess =
                                  int.tryParse(_guessController.text) ?? 0;
                              controller.submit(guess);
                              final result = ref
                                  .read(careerBreakpointControllerProvider)
                                  .value
                                  ?.result;
                              ref
                                  .read(analyticsServiceProvider)
                                  .track(
                                    AnalyticsEvent.gameCompleted(
                                      gameId: 'career_breakpoint',
                                      matchId: matchId,
                                      score: result?.points ?? 0,
                                    ),
                                  );
                              _recordHotSeatAnswer(result);
                            },
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            if (_showStartCountdown)
              StartCountdownOverlay(
                goLabel: l10n.startCountdownGo,
                onFinished: () {
                  setState(() => _showStartCountdown = false);
                  _startTicking();
                },
              ),
            if (hotSeat != null && hotSeat.phase == HotSeatPhase.handoff)
              HotSeatHandoffOverlay(
                onReady: () {
                  _guessController.clear();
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
                    _guessController.clear();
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
