import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_engine/game_engine.dart';
import 'package:localization/localization.dart';

import '../../../../../app/providers/core_providers.dart';
import '../controllers/one_club_players_controller.dart';

String _promptText(AppLocalizations l10n, OneClubPlayersQuestion question) =>
    switch (question.promptType) {
      OneClubPromptType.entireCareerAtOneClub => l10n.oneClubPromptEntireCareer(
        question.player.fullName,
      ),
      OneClubPromptType.moreThanTenYearsProfessional =>
        l10n.oneClubPromptMoreThanTenYears(question.player.fullName),
    };

class OneClubPlayersScreen extends ConsumerStatefulWidget {
  const OneClubPlayersScreen({super.key});

  @override
  ConsumerState<OneClubPlayersScreen> createState() =>
      _OneClubPlayersScreenState();
}

class _OneClubPlayersScreenState extends ConsumerState<OneClubPlayersScreen> {
  Timer? _timer;

  void _scheduleTimeout() {
    _timer?.cancel();
    _timer = Timer(oneClubPlayersTimeLimit, () {
      if (!mounted) return;
      ref.read(oneClubPlayersControllerProvider.notifier).timeOut();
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

    ref.listen(oneClubPlayersControllerProvider, (previous, next) {
      final question = next.value?.question;
      if (question != null &&
          previous?.value?.question.player.internalId !=
              question.player.internalId) {
        _scheduleTimeout();
      }
    });

    return Scaffold(
      appBar: AppBar(title: Text(l10n.gameOneClubPlayersTitle)),
      body: SafeArea(
        child: ResponsivePageContainer(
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
                        label: l10n.tutorialReplay,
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
  }
}
