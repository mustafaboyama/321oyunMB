import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:onboarding_domain/onboarding_domain.dart';

import 'core_providers.dart';

final hasSeenFavoriteTeamPromptProvider = FutureProvider<bool>((ref) {
  return ref.watch(onboardingRepositoryProvider).hasSeenFavoriteTeamPrompt();
});

final selectedInterestIdsProvider = FutureProvider<Set<String>>((ref) {
  return ref.watch(onboardingRepositoryProvider).getSelectedInterestIds();
});

final hasSeenInterestsPromptProvider = FutureProvider<bool>((ref) {
  return ref.watch(onboardingRepositoryProvider).hasSeenInterestsPrompt();
});

/// Drives the 10-step tutorial (spec §17): persisted progress, next/back
/// navigation, skip, and replay-from-settings.
final class TutorialController extends AsyncNotifier<TutorialProgress> {
  @override
  Future<TutorialProgress> build() {
    return ref.watch(onboardingRepositoryProvider).getTutorialProgress();
  }

  Future<void> next(int totalSteps) async {
    final current = state.value ?? const TutorialProgress();
    final nextIndex = current.currentStepIndex + 1;
    final updated = nextIndex >= totalSteps
        ? current.copyWith(currentStepIndex: totalSteps - 1, completed: true)
        : current.copyWith(currentStepIndex: nextIndex);
    await _persist(updated);
  }

  Future<void> back() async {
    final current = state.value ?? const TutorialProgress();
    if (current.currentStepIndex == 0) return;
    await _persist(
      current.copyWith(currentStepIndex: current.currentStepIndex - 1),
    );
  }

  Future<void> skip() async {
    final current = state.value ?? const TutorialProgress();
    await _persist(current.copyWith(skipped: true));
  }

  Future<void> replay() async {
    await ref.read(onboardingRepositoryProvider).resetTutorial();
    state = const AsyncData(TutorialProgress());
  }

  Future<void> _persist(TutorialProgress progress) async {
    await ref
        .read(onboardingRepositoryProvider)
        .updateTutorialProgress(progress);
    state = AsyncData(progress);
  }
}

final tutorialControllerProvider =
    AsyncNotifierProvider<TutorialController, TutorialProgress>(
      TutorialController.new,
    );
