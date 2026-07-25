import 'package:shared_models/shared_models.dart';

import '../entities/tutorial_progress.dart';

/// Tracks everything about the onboarding flow (spec §6) that must survive
/// an app restart: selected language, whether optional prompts were
/// already shown, selected interests, and tutorial progress. The only
/// implementation is [MockOnboardingRepository] — see its doc comment.
abstract interface class OnboardingRepository {
  Future<LocaleTag?> getSelectedLocale();
  Future<void> setSelectedLocale(LocaleTag locale);

  Future<bool> hasSeenLanguagePopup();
  Future<void> markLanguagePopupSeen();

  /// Kept for backward compatibility with any data already written by an
  /// older build — the app no longer gates the mandatory onboarding flow
  /// on this (favorite-team selection moved to an on-demand editor inside
  /// Profile, not a forced post-registration step). Safe to leave
  /// unused/deprecated rather than removed: no destructive migration of
  /// existing stored values.
  Future<bool> hasSeenFavoriteTeamPrompt();
  Future<void> markFavoriteTeamPromptSeen();

  /// A social sign-in user completing missing profile fields (spec §10)
  /// is tracked here rather than solely on `AuthSession.
  /// requiresProfileCompletion` — the mock auth session's flag has no
  /// clean way to flip back to `false` without re-triggering a sign-in,
  /// so the app's router treats this flag as the actual source of truth
  /// once the user has been through the screen once.
  Future<bool> hasCompletedProfileAfterSocialSignIn();
  Future<void> markProfileCompletedAfterSocialSignIn();

  /// Kept for backward compatibility with any data already written by an
  /// older build — the interests step was removed from the mandatory
  /// onboarding/registration flow entirely and has no other UI entry
  /// point today. Safe to leave unused/deprecated rather than removed.
  Future<bool> hasSeenInterestsPrompt();
  Future<void> markInterestsPromptSeen();

  Future<Set<String>> getSelectedInterestIds();
  Future<void> setSelectedInterestIds(Set<String> interestIds);

  Future<TutorialProgress> getTutorialProgress();
  Future<void> updateTutorialProgress(TutorialProgress progress);

  /// Used by "Replay tutorial" in settings (spec §17).
  Future<void> resetTutorial();

  /// `null` if the tutorial has never been completed or skipped on this
  /// device. Compared against `kCurrentTutorialVersion` (see
  /// `tutorial_version.dart`) to decide whether to show the tutorial
  /// again after its content changes, without re-showing it just because
  /// the app itself shipped a new build — see that constant's doc
  /// comment for why a version number is used instead of a boolean.
  Future<int?> getLastSeenTutorialVersion();
  Future<void> setLastSeenTutorialVersion(int version);
}
