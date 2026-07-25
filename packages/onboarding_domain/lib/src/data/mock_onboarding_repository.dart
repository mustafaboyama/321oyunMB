import 'dart:convert';

import 'package:shared_models/shared_models.dart';

import '../domain/entities/tutorial_progress.dart';
import '../domain/repositories/onboarding_repository.dart';

/// DEVELOPMENT-ONLY [OnboardingRepository] backed by an injected
/// [KeyValueStore]. Persistence quality (survives restart or not) depends
/// entirely on which [KeyValueStore] the app supplies — see
/// `docs/architecture.md` §4.
final class MockOnboardingRepository implements OnboardingRepository {
  MockOnboardingRepository({required KeyValueStore store})
    : _store = store; // ignore: prefer_initializing_formals

  static const _localeKey = 'onboarding_domain.locale';
  static const _languagePopupSeenKey = 'onboarding_domain.language_popup_seen';
  static const _favoriteTeamPromptSeenKey =
      'onboarding_domain.favorite_team_prompt_seen';
  static const _socialProfileCompletedKey =
      'onboarding_domain.social_profile_completed';
  static const _interestsPromptSeenKey =
      'onboarding_domain.interests_prompt_seen';
  static const _interestsKey = 'onboarding_domain.interests';
  static const _tutorialProgressKey = 'onboarding_domain.tutorial_progress';
  static const _lastSeenTutorialVersionKey =
      'onboarding_domain.last_seen_tutorial_version';

  final KeyValueStore _store;

  @override
  Future<LocaleTag?> getSelectedLocale() async {
    final raw = await _store.read(_localeKey);
    if (raw == null) return null;
    return LocaleTag(raw);
  }

  @override
  Future<void> setSelectedLocale(LocaleTag locale) =>
      _store.write(_localeKey, locale.value);

  @override
  Future<bool> hasSeenLanguagePopup() async =>
      (await _store.read(_languagePopupSeenKey)) == 'true';

  @override
  Future<void> markLanguagePopupSeen() =>
      _store.write(_languagePopupSeenKey, 'true');

  @override
  Future<bool> hasSeenFavoriteTeamPrompt() async =>
      (await _store.read(_favoriteTeamPromptSeenKey)) == 'true';

  @override
  Future<void> markFavoriteTeamPromptSeen() =>
      _store.write(_favoriteTeamPromptSeenKey, 'true');

  @override
  Future<bool> hasCompletedProfileAfterSocialSignIn() async =>
      (await _store.read(_socialProfileCompletedKey)) == 'true';

  @override
  Future<void> markProfileCompletedAfterSocialSignIn() =>
      _store.write(_socialProfileCompletedKey, 'true');

  @override
  Future<bool> hasSeenInterestsPrompt() async =>
      (await _store.read(_interestsPromptSeenKey)) == 'true';

  @override
  Future<void> markInterestsPromptSeen() =>
      _store.write(_interestsPromptSeenKey, 'true');

  @override
  Future<Set<String>> getSelectedInterestIds() async {
    final raw = await _store.read(_interestsKey);
    if (raw == null || raw.isEmpty) return const {};
    return (jsonDecode(raw) as List<dynamic>).cast<String>().toSet();
  }

  @override
  Future<void> setSelectedInterestIds(Set<String> interestIds) =>
      _store.write(_interestsKey, jsonEncode(interestIds.toList()));

  @override
  Future<TutorialProgress> getTutorialProgress() async {
    final raw = await _store.read(_tutorialProgressKey);
    if (raw == null) return const TutorialProgress();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return TutorialProgress(
      currentStepIndex: json['currentStepIndex'] as int,
      totalSteps: json['totalSteps'] as int,
      completed: json['completed'] as bool,
      skipped: json['skipped'] as bool,
    );
  }

  @override
  Future<void> updateTutorialProgress(TutorialProgress progress) =>
      _store.write(
        _tutorialProgressKey,
        jsonEncode({
          'currentStepIndex': progress.currentStepIndex,
          'totalSteps': progress.totalSteps,
          'completed': progress.completed,
          'skipped': progress.skipped,
        }),
      );

  @override
  Future<void> resetTutorial() => _store.delete(_tutorialProgressKey);

  @override
  Future<int?> getLastSeenTutorialVersion() async {
    final raw = await _store.read(_lastSeenTutorialVersionKey);
    return raw == null ? null : int.tryParse(raw);
  }

  @override
  Future<void> setLastSeenTutorialVersion(int version) =>
      _store.write(_lastSeenTutorialVersionKey, version.toString());
}
