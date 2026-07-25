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
import '../controllers/one_club_players_controller.dart';

const Duration _tickInterval = Duration(milliseconds: 100);

String _promptText(AppLocalizations l10n, OneClubPlayersQuestion question) =>
    switch (question.promptType) {
      OneClubPromptType.entireCareerAtOneClub => l10n.oneClubPromptEntireCareer(
        question.player.fullName,
      ),
      OneClubPromptType.moreThanTenYearsProfessional =>
        l10n.oneClubPromptMoreThanTenYears(question.player.fullName),
    };

class OneClubPlayersScreen extends ConsumerStatefulWidget {
  const OneClubPlayersScreen({this.args, super.key});

  final PracticeGameArgs? args;

  @override
  ConsumerState<OneClubPlayersScreen> createState() =>
      _OneClubPlayersScreenState();
}

class _OneClubPlayersScreenState extends ConsumerState<OneClubPlayersScreen> {
  Timer? _timer;
  Duration _remaining = oneClubPlayersTimeLimit;

  // Shown once per screen visit, not per question — see
  // `docs/daily-game.md`'s sibling doc, `docs/game-rules.md`, for why
  // firing it on every "next question" would add friction instead of
  // "game feel". The very first question's countdown must not start
  // ticking until this finishes (see `_startTicking`/`onFinished` below).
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
              .read(oneClubPlayersControllerProvider.notifier)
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
    setState(() => _remaining = oneClubPlayersTimeLimit);
    _timer = Timer.periodic(_tickInterval, (timer) {
      final next = _remaining - _tickInterval;
      if (next <= Duration.zero) {
        timer.cancel();
        setState(() => _remaining = Duration.zero);
        ref.read(oneClubPlayersControllerProvider.notifier).timeOut();
        _recordHotSeatAnswer(
          ref.read(oneClubPlayersControllerProvider).value?.result,
        );
        return;
      }
      setState(() => _remaining = next);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stateAsync = ref.watch(oneClubPlayersControllerProvider);
    final controller = ref.read(oneClubPlayersControllerProvider.notifier);
    final hotSeat = _hotSeat;

    ref.listen(oneClubPlayersControllerProvider, (previous, next) {
      final question = next.value?.question;
      if (question != null &&
          previous?.value?.question.player.internalId !=
              question.player.internalId) {
        // While the start overlay is still showing, its own `onFinished`
        // is what starts the first question's timer instead — starting
        // it here too would burn part of the 3-second budget under the
        // overlay before the player can even see the question.
        if (!_showStartCountdown) _startTicking();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.gameOneClubPlayersTitle),
        bottom: hotSeat != null && !hotSeat.isMatchComplete
            ? HotSeatTurnBanner(session: hotSeat)
            : null,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            ResponsivePageContainer(
              maxWidth: 480,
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
                        if (!_showStartCountdown && !state.isAnswered)
                          CircularCountdownRing(
                            remaining: _remaining,
                            total: oneClubPlayersTimeLimit,
                          ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          _promptText(l10n, state.question),
                          style: Theme.of(context).textTheme.headlineMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        if (state.isAnswered) ...[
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
                                      gameId: 'one_club_players',
                                      matchId: matchId,
                                    ),
                                  );
                              controller.nextQuestion();
                            },
                          ),
                        ] else
                          Row(
                            children: [
                              Expanded(
                                child: PrimaryButton(
                                  label: l10n.commonYes,
                                  onPressed: () => _submit(true, matchId),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: SecondaryButton(
                                  label: l10n.commonNo,
                                  onPressed: () => _submit(false, matchId),
                                ),
                              ),
                            ],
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
                onFinished: () {
                  setState(() => _showStartCountdown = false);
                  _startTicking();
                },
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

  void _submit(bool answer, String matchId) {
    _timer?.cancel();
    final controller = ref.read(oneClubPlayersControllerProvider.notifier);
    controller.answer(answer);
    final result = ref.read(oneClubPlayersControllerProvider).value?.result;
    ref
        .read(analyticsServiceProvider)
        .track(
          AnalyticsEvent.gameCompleted(
            gameId: 'one_club_players',
            matchId: matchId,
            score: result?.points ?? 0,
          ),
        );
    _recordHotSeatAnswer(result);
  }
}
