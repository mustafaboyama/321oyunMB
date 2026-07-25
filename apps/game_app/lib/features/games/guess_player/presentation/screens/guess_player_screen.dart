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
import '../../../common/presentation/widgets/player_guess_form.dart';
import '../controllers/guess_player_controller.dart';

/// Derives each clue's display text from the underlying facts on
/// [question] — not stored redundantly on the question itself, the same
/// "derive display text from data" pattern `one_club_players_screen.dart`'s
/// `_promptText` already uses. Fixed order, matching the reference
/// implementation: nationality, position, birth year, one club, full route.
String _clueText(
  AppLocalizations l10n,
  GuessPlayerQuestion question,
  int clueNumber,
) {
  switch (clueNumber) {
    case 1:
      return l10n.guessPlayerClueNationality(
        question.player.nationalityCountryCode,
      );
    case 2:
      return l10n.guessPlayerCluePosition(question.player.position);
    case 3:
      return l10n.guessPlayerClueBirthYear(question.player.dateOfBirth!.year);
    case 4:
      final firstEntry = question.careerRoute.first;
      final teamName =
          question.teamsById[firstEntry.teamId]?.name ?? firstEntry.teamId;
      return l10n.guessPlayerClueOneClub(teamName);
    case 5:
      final route = question.careerRoute
          .map(
            (entry) =>
                question.teamsById[entry.teamId]?.shortName ?? entry.teamId,
          )
          .join(' → ');
      return l10n.guessPlayerClueFullRoute(route);
    default:
      return '';
  }
}

class GuessPlayerScreen extends ConsumerStatefulWidget {
  const GuessPlayerScreen({this.args, super.key});

  final PracticeGameArgs? args;

  @override
  ConsumerState<GuessPlayerScreen> createState() => _GuessPlayerScreenState();
}

class _GuessPlayerScreenState extends ConsumerState<GuessPlayerScreen> {
  // See `one_club_players_screen.dart`'s identical field — shown once per
  // screen visit. This game has no timer, so there's no ticking clock to
  // gate behind `onFinished` the way the timed games do.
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
              .read(guessPlayerControllerProvider.notifier)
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
    final stateAsync = ref.watch(guessPlayerControllerProvider);
    final controller = ref.read(guessPlayerControllerProvider.notifier);
    final playersAsync = ref.watch(allFootballPlayersProvider);
    final hotSeat = _hotSeat;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.gameGuessPlayerTitle),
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

                  void trackCompleted(int score) {
                    ref
                        .read(analyticsServiceProvider)
                        .track(
                          AnalyticsEvent.gameCompleted(
                            gameId: 'guess_player',
                            matchId: matchId,
                            score: score,
                          ),
                        );
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (
                          var clue = 1;
                          clue <= state.revealedClueCount;
                          clue++
                        )
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.sm,
                            ),
                            child: AppCard(
                              child: Row(
                                children: [
                                  Text(
                                    clue.toString().padLeft(2, '0'),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.labelSmall,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      _clueText(l10n, state.question, clue),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        const SizedBox(height: AppSpacing.md),
                        if (state.isAnswered) ...[
                          Text(
                            state.result!.isCorrect
                                ? l10n.guessPlayerCorrectAnswer(
                                    state.question.player.fullName,
                                  )
                                : l10n.guessPlayerRevealedAnswer(
                                    state.question.player.fullName,
                                  ),
                            style: Theme.of(context).textTheme.headlineSmall,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '${state.result!.points} / ${state.result!.maxPoints}',
                            style: Theme.of(context).textTheme.headlineMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          PrimaryButton(
                            label: l10n.gamePlayAgain,
                            onPressed: () {
                              ref
                                  .read(analyticsServiceProvider)
                                  .track(
                                    AnalyticsEvent.gameStarted(
                                      gameId: 'guess_player',
                                      matchId: matchId,
                                    ),
                                  );
                              controller.nextQuestion();
                            },
                          ),
                        ] else ...[
                          playersAsync.when(
                            loading: () => const LoadingStateView(),
                            error: (error, stackTrace) =>
                                ErrorStateView(message: l10n.errorUnknown),
                            data: (players) => PlayerGuessForm(
                              players: players,
                              answerLabel: l10n.guessPlayerAnswerLabel,
                              submitLabel: l10n.guessPlayerSubmit,
                              onSubmit: (player) async {
                                controller.submit(player);
                                final result = ref
                                    .read(guessPlayerControllerProvider)
                                    .value
                                    ?.result;
                                trackCompleted(result?.points ?? 0);
                                _recordHotSeatAnswer(result);
                              },
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          if (state.allCluesRevealed)
                            SecondaryButton(
                              label: l10n.guessPlayerGiveUp,
                              onPressed: () {
                                controller.giveUp();
                                trackCompleted(0);
                                _recordHotSeatAnswer(
                                  ref
                                      .read(guessPlayerControllerProvider)
                                      .value
                                      ?.result,
                                );
                              },
                            )
                          else
                            SecondaryButton(
                              label: l10n.guessPlayerRevealNext,
                              onPressed: controller.revealNextClue,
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
