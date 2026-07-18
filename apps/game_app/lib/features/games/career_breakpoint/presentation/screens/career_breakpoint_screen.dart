import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_engine/game_engine.dart';
import 'package:localization/localization.dart';

import '../../../../../app/providers/core_providers.dart';
import '../controllers/career_breakpoint_controller.dart';

String _statLabel(AppLocalizations l10n, CareerStatType type) => switch (type) {
  CareerStatType.appearances => l10n.careerBreakpointStatAppearances,
  CareerStatType.goals => l10n.careerBreakpointStatGoals,
  CareerStatType.assists => l10n.careerBreakpointStatAssists,
};

class CareerBreakpointScreen extends ConsumerStatefulWidget {
  const CareerBreakpointScreen({super.key});

  @override
  ConsumerState<CareerBreakpointScreen> createState() =>
      _CareerBreakpointScreenState();
}

class _CareerBreakpointScreenState
    extends ConsumerState<CareerBreakpointScreen> {
  final _guessController = TextEditingController();

  @override
  void dispose() {
    _guessController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stateAsync = ref.watch(careerBreakpointControllerProvider);
    final controller = ref.read(careerBreakpointControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.gameCareerBreakpointTitle)),
      body: SafeArea(
        child: ResponsivePageContainer(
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
                        label: l10n.tutorialReplay,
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
                        },
                      ),
                    ],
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
