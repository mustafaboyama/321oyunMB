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
import '../controllers/missing_club_controller.dart';

const Duration _tickInterval = Duration(milliseconds: 100);

class MissingClubScreen extends ConsumerStatefulWidget {
  const MissingClubScreen({this.args, super.key});

  final PracticeGameArgs? args;

  @override
  ConsumerState<MissingClubScreen> createState() => _MissingClubScreenState();
}

class _MissingClubScreenState extends ConsumerState<MissingClubScreen> {
  Timer? _timer;
  Duration _remaining = missingClubTimeLimit;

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
              .read(missingClubControllerProvider.notifier)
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
    setState(() => _remaining = missingClubTimeLimit);
    _timer = Timer.periodic(_tickInterval, (timer) {
      final next = _remaining - _tickInterval;
      if (next <= Duration.zero) {
        timer.cancel();
        setState(() => _remaining = Duration.zero);
        ref.read(missingClubControllerProvider.notifier).timeOut();
        _recordHotSeatAnswer(
          ref.read(missingClubControllerProvider).value?.result,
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

  bool _sameQuestion(MissingClubQuestion? a, MissingClubQuestion b) =>
      a?.player.internalId == b.player.internalId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stateAsync = ref.watch(missingClubControllerProvider);
    final controller = ref.read(missingClubControllerProvider.notifier);
    final hotSeat = _hotSeat;

    ref.listen(missingClubControllerProvider, (previous, next) {
      final question = next.value?.question;
      if (question != null &&
          !_sameQuestion(previous?.value?.question, question)) {
        if (!_showStartCountdown) _startTicking();
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.gameMissingClubTitle),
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

                  void answer(String teamId) {
                    _timer?.cancel();
                    controller.submit(teamId);
                    final result = ref
                        .read(missingClubControllerProvider)
                        .value
                        ?.result;
                    ref
                        .read(analyticsServiceProvider)
                        .track(
                          AnalyticsEvent.gameCompleted(
                            gameId: 'missing_club',
                            matchId: matchId,
                            score: result?.points ?? 0,
                          ),
                        );
                    _recordHotSeatAnswer(result);
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      children: [
                        if (!_showStartCountdown && !state.isAnswered)
                          CircularCountdownRing(
                            remaining: _remaining,
                            total: missingClubTimeLimit,
                          ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          l10n.missingClubPrompt(
                            state.question.player.fullName,
                          ),
                          style: Theme.of(context).textTheme.headlineSmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _RouteRow(state: state),
                        const SizedBox(height: AppSpacing.lg),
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
                                      gameId: 'missing_club',
                                      matchId: matchId,
                                    ),
                                  );
                              controller.nextQuestion();
                            },
                          ),
                        ] else
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              for (final option in state.question.options)
                                _OptionCard(
                                  team: option,
                                  onTap: () => answer(option.internalId),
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
}

class _RouteRow extends StatelessWidget {
  const _RouteRow({required this.state});

  final MissingClubState state;

  @override
  Widget build(BuildContext context) {
    final route = state.question.careerRoute;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (var i = 0; i < route.length; i++) ...[
          if (i > 0) const Icon(Icons.arrow_forward, size: 16),
          if (i == state.question.redactedIndex && !state.isAnswered)
            const _MysteryChip()
          else
            _RouteTeamChip(teamId: route[i].teamId, question: state.question),
        ],
      ],
    );
  }
}

class _RouteTeamChip extends StatelessWidget {
  const _RouteTeamChip({required this.teamId, required this.question});

  final String teamId;
  final MissingClubQuestion question;

  @override
  Widget build(BuildContext context) {
    // `teamsById` deliberately excludes the redacted stop's team (see its
    // doc comment) — once answered, that team is only resolvable via
    // `options` (which always includes the correct team alongside the
    // distractors), so fall back to it for the now-safe-to-reveal slot.
    final team =
        question.teamsById[teamId] ??
        question.options.where((t) => t.internalId == teamId).firstOrNull;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TeamCrestPlaceholder(
          teamName: team?.name ?? teamId,
          teamId: teamId,
          size: 36,
        ),
        SizedBox(
          width: 60,
          child: Text(
            team?.shortName ?? teamId,
            style: Theme.of(context).textTheme.labelSmall,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _MysteryChip extends StatelessWidget {
  const _MysteryChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.disabled,
        borderRadius: BorderRadius.circular(9),
      ),
      child: const Text(
        '?',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({required this.team, required this.onTap});

  final FootballTeam team;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 140,
      child: AppCard(
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TeamCrestPlaceholder(teamName: team.name, teamId: team.internalId),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                team.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
