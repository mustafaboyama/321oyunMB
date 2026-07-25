import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:football_data/football_data.dart';
import 'package:game_engine/game_engine.dart';
import 'package:localization/localization.dart';

import '../../../../../app/providers/core_providers.dart';
import '../../../common/hot_seat_session.dart';
import '../../../common/practice_game_args.dart';
import '../../../common/presentation/widgets/hot_seat_overlays.dart';
import '../../../common/presentation/widgets/player_guess_form.dart';
import '../controllers/team_intersection_controller.dart';

const Duration _tickInterval = Duration(milliseconds: 100);

class TeamIntersectionScreen extends ConsumerStatefulWidget {
  const TeamIntersectionScreen({this.args, super.key});

  final PracticeGameArgs? args;

  @override
  ConsumerState<TeamIntersectionScreen> createState() =>
      _TeamIntersectionScreenState();
}

class _TeamIntersectionScreenState
    extends ConsumerState<TeamIntersectionScreen> {
  Timer? _timer;
  Duration _remaining = teamIntersectionTimeLimit;

  // See `one_club_players_screen.dart`'s identical field for why this is
  // per-screen-visit, not per-question.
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
              .read(teamIntersectionControllerProvider.notifier)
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
    setState(() => _remaining = teamIntersectionTimeLimit);
    _timer = Timer.periodic(_tickInterval, (timer) {
      final next = _remaining - _tickInterval;
      if (next <= Duration.zero) {
        timer.cancel();
        setState(() => _remaining = Duration.zero);
        ref.read(teamIntersectionControllerProvider.notifier).timeOut();
        _recordHotSeatAnswer(
          ref.read(teamIntersectionControllerProvider).value?.result,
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

  bool _sameQuestion(TeamIntersectionQuestion? a, TeamIntersectionQuestion b) {
    if (a == null) return false;
    String key(TeamIntersectionQuestion q) =>
        q.teams.map((team) => team.internalId).join(',');
    return key(a) == key(b);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stateAsync = ref.watch(teamIntersectionControllerProvider);
    final controller = ref.read(teamIntersectionControllerProvider.notifier);
    final playersAsync = ref.watch(allFootballPlayersProvider);
    final hotSeat = _hotSeat;

    ref.listen(teamIntersectionControllerProvider, (previous, next) {
      final question = next.value?.question;
      if (question != null &&
          !_sameQuestion(previous?.value?.question, question)) {
        if (!_showStartCountdown) _startTicking();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.gameTeamIntersectionTitle),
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
                  final matchId =
                      'local-${state.question.teams.map((t) => t.internalId).join('-')}';
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      children: [
                        if (!_showStartCountdown && !state.isAnswered)
                          CircularCountdownRing(
                            remaining: _remaining,
                            total: teamIntersectionTimeLimit,
                          ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          l10n.teamIntersectionPrompt,
                          style: Theme.of(context).textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: AppSpacing.md,
                          runSpacing: AppSpacing.sm,
                          children: [
                            for (final team in state.question.teams)
                              _TeamChip(team: team),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        if (state.isAnswered)
                          _ResultBlock(state: state, l10n: l10n)
                        else
                          playersAsync.when(
                            loading: () => const LoadingStateView(),
                            error: (error, stackTrace) =>
                                ErrorStateView(message: l10n.errorUnknown),
                            data: (players) => PlayerGuessForm(
                              players: players,
                              answerLabel: l10n.teamIntersectionAnswerLabel,
                              submitLabel: l10n.teamIntersectionSubmit,
                              onSubmit: (player) async {
                                await controller.submit(player);
                                _timer?.cancel();
                                final result = ref
                                    .read(teamIntersectionControllerProvider)
                                    .value
                                    ?.result;
                                ref
                                    .read(analyticsServiceProvider)
                                    .track(
                                      AnalyticsEvent.gameCompleted(
                                        gameId: 'team_intersection',
                                        matchId: matchId,
                                        score: result?.points ?? 0,
                                      ),
                                    );
                                _recordHotSeatAnswer(result);
                              },
                            ),
                          ),
                        if (state.isAnswered) ...[
                          const SizedBox(height: AppSpacing.md),
                          PrimaryButton(
                            label: l10n.gamePlayAgain,
                            onPressed: () {
                              ref
                                  .read(analyticsServiceProvider)
                                  .track(
                                    AnalyticsEvent.gameStarted(
                                      gameId: 'team_intersection',
                                      matchId: matchId,
                                    ),
                                  );
                              controller.nextQuestion();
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

class _TeamChip extends StatelessWidget {
  const _TeamChip({required this.team});

  final FootballTeam team;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TeamCrestPlaceholder(
          teamName: team.name,
          teamId: team.internalId,
          size: 48,
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 76,
          child: Text(
            team.shortName,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ),
      ],
    );
  }
}

class _ResultBlock extends StatelessWidget {
  const _ResultBlock({required this.state, required this.l10n});

  final TeamIntersectionState state;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          '${state.result!.points} / ${state.result!.maxPoints}',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(l10n.teamIntersectionMatchCount(state.matchCount ?? 0)),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.teamIntersectionBestAnswer(
            state.question.bestAnswerPlayerName,
            state.question.bestMatchCount,
          ),
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
