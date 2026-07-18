import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';

import '../../../../app/providers/core_providers.dart';
import '../../../../app/providers/onboarding_providers.dart';
import '../tutorial/tutorial_step_config.dart';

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
      body: SafeArea(
        child: ResponsivePageContainer(
          maxWidth: 560,
          child: progressAsync.when(
            loading: () => const LoadingStateView(),
            error: (error, stackTrace) =>
                ErrorStateView(message: l10n.errorUnknown),
            data: (progress) {
              if (progress.isFinished) return const SizedBox.shrink();
              final index = progress.currentStepIndex;
              final step = tutorialSteps[index];
              final controller = ref.read(tutorialControllerProvider.notifier);

              return Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextActionButton(
                        label: l10n.tutorialSkip,
                        onPressed: () {
                          ref
                              .read(analyticsServiceProvider)
                              .track(
                                AnalyticsEvent.tutorialSkipped(
                                  stepIndex: index,
                                ),
                              );
                          controller.skip();
                        },
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      step.icon,
                      size: 72,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (step.isPreviewOnly) ...[
                      AppBadge(
                        label: l10n.commonPreview,
                        tone: AppBadgeTone.info,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    Text(
                      tutorialStepTitle(l10n, index),
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      tutorialStepBody(l10n, index),
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const Spacer(),
                    Text(
                      l10n.tutorialProgress(
                        progress.displayStep,
                        progress.totalSteps,
                      ),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        if (index > 0)
                          Expanded(
                            child: SecondaryButton(
                              label: l10n.commonBack,
                              onPressed: controller.back,
                            ),
                          ),
                        if (index > 0) const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: PrimaryButton(
                            label: index == progress.totalSteps - 1
                                ? l10n.commonDone
                                : l10n.commonNext,
                            onPressed: () {
                              ref
                                  .read(analyticsServiceProvider)
                                  .track(
                                    AnalyticsEvent.tutorialStepCompleted(
                                      stepIndex: index,
                                      totalSteps: progress.totalSteps,
                                    ),
                                  );
                              controller.next(progress.totalSteps);
                            },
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
}
