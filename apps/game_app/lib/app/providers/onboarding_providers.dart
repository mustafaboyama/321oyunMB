import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:football_data/football_data.dart';
import 'package:onboarding_domain/onboarding_domain.dart';

import 'core_providers.dart';

/// The full team list shown on `FavoriteTeamScreen`, now an on-demand
/// editor reached from Profile rather than a one-time onboarding step —
/// still `autoDispose` since nothing needs the list cached once the user
/// navigates away.
final footballTeamsProvider = FutureProvider.autoDispose<List<FootballTeam>>(
  (ref) =>
      ref.watch(footballDataRepositoryProvider).getTeams(const TeamQuery()),
);

/// Drives the 10-step tutorial (spec §17): persisted progress, next/back
/// navigation, skip, and replay-from-settings. Also owns updating
/// [kCurrentTutorialVersion]'s "last seen" marker on completion/skip —
/// see `OnboardingRepository.setLastSeenTutorialVersion`'s doc comment.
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
    final repository = ref.read(onboardingRepositoryProvider);
    await repository.updateTutorialProgress(progress);
    if (progress.isFinished) {
      // Completing OR skipping both count as "seen" (product decision —
      // a skip must not leave the user stuck re-seeing the tutorial on
      // every subsequent redirect check). Only a genuine tutorial-content
      // version bump ever shows it again after this.
      await repository.setLastSeenTutorialVersion(kCurrentTutorialVersion);
    }
    state = AsyncData(progress);
  }
}

final tutorialControllerProvider =
    AsyncNotifierProvider<TutorialController, TutorialProgress>(
      TutorialController.new,
    );
