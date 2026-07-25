import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:onboarding_domain/onboarding_domain.dart';

import '../../../../app/providers/core_providers.dart';
import '../../../../app/providers/onboarding_providers.dart';
import '../tutorial/tutorial_step_config.dart';

/// A real app screen dimmed behind a small, bottom-anchored card — not a
/// full-screen slide — so each step visibly points at the actual screen it
/// describes (spec §17: "the real screen or tab being described must
/// appear, fully and correctly, in the background"). The background is
/// never interactive: [IgnorePointer] plus `AppShell(interactive: false)`
/// (see `tutorial_step_config.dart`) both block taps from reaching it.
class TutorialScreen extends ConsumerWidget {
  const TutorialScreen({required this.onFinished, super.key});

  final VoidCallback onFinished;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final progressAsync = ref.watch(tutorialControllerProvider);

    ref.listen(tutorialControllerProvider, (previous, next) {
      final progress = next.value;
      if (progress != null && progress.isFinished) onFinished();
    });

    return Scaffold(
      body: progressAsync.when(
        loading: () => const LoadingStateView(),
        error: (error, stackTrace) =>
            ErrorStateView(message: l10n.errorUnknown),
        data: (progress) {
          if (progress.isFinished) return const SizedBox.shrink();
          final index = progress.currentStepIndex;
          final step = tutorialSteps[index];

          return Stack(
            fit: StackFit.expand,
            children: [
              IgnorePointer(child: Builder(builder: step.background)),
              const Positioned.fill(child: _DimScrim()),
              SafeArea(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: _TutorialCard(
                    l10n: l10n,
                    step: step,
                    index: index,
                    progress: progress,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Darkens toward the bottom, where the card sits, while staying lighter
/// near the top so the real screen underneath stays clearly recognizable
/// (spec: "background visible enough, but must not block the tutorial
/// text from being readable").
class _DimScrim extends StatelessWidget {
  const _DimScrim();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0, 0.5, 1],
            colors: [
              Colors.black.withValues(alpha: 0.05),
              Colors.black.withValues(alpha: 0.35),
              Colors.black.withValues(alpha: 0.72),
            ],
          ),
        ),
      ),
    );
  }
}

class _TutorialCard extends ConsumerWidget {
  const _TutorialCard({
    required this.l10n,
    required this.step,
    required this.index,
    required this.progress,
  });

  final AppLocalizations l10n;
  final TutorialStepDefinition step;
  final int index;
  final TutorialProgress progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(tutorialControllerProvider.notifier);
    final isLastStep = index == progress.totalSteps - 1;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: AppShadows.medium,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(step.icon, color: AppColors.primaryGreenDark, size: 22),
                const SizedBox(width: AppSpacing.sm),
                if (step.isPreviewOnly) ...[
                  AppBadge(label: l10n.commonPreview, tone: AppBadgeTone.info),
                  const SizedBox(width: AppSpacing.sm),
                ],
                const Spacer(),
                Text(
                  l10n.tutorialProgress(
                    progress.displayStep,
                    progress.totalSteps,
                  ),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(width: AppSpacing.sm),
                TextActionButton(
                  label: l10n.tutorialSkip,
                  onPressed: () {
                    ref
                        .read(analyticsServiceProvider)
                        .track(
                          AnalyticsEvent.tutorialSkipped(stepIndex: index),
                        );
                    controller.skip();
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              tutorialStepTitle(l10n, index),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              tutorialStepBody(l10n, index),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                if (index > 0)
                  Expanded(
                    child: SecondaryGameButton(
                      label: l10n.commonBack,
                      onPressed: controller.back,
                    ),
                  ),
                if (index > 0) const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: PrimaryGameButton(
                    label: isLastStep ? l10n.commonDone : l10n.commonNext,
                    onPressed: () {
                      final analytics = ref.read(analyticsServiceProvider);
                      analytics.track(
                        AnalyticsEvent.tutorialStepCompleted(
                          stepIndex: index,
                          totalSteps: progress.totalSteps,
                        ),
                      );
                      if (isLastStep) {
                        analytics.track(AnalyticsEvent.tutorialCompleted());
                      }
                      controller.next(progress.totalSteps);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
