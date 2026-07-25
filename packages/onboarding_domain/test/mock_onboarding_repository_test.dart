import 'package:onboarding_domain/onboarding_domain.dart';
import 'package:shared_models/shared_models.dart';
import 'package:test/test.dart';

void main() {
  late MockOnboardingRepository repository;

  setUp(() {
    repository = MockOnboardingRepository(store: InMemoryKeyValueStore());
  });

  group('language', () {
    test('returns null before a locale has ever been set', () async {
      expect(await repository.getSelectedLocale(), isNull);
    });

    test('persists a selected locale', () async {
      await repository.setSelectedLocale(LocaleTag('tr'));
      expect((await repository.getSelectedLocale())?.value, 'tr');
    });

    test('language popup defaults to not-seen', () async {
      expect(await repository.hasSeenLanguagePopup(), isFalse);
      await repository.markLanguagePopupSeen();
      expect(await repository.hasSeenLanguagePopup(), isTrue);
    });
  });

  group('favorite team prompt', () {
    test('defaults to not-seen and can be marked seen once', () async {
      expect(await repository.hasSeenFavoriteTeamPrompt(), isFalse);
      await repository.markFavoriteTeamPromptSeen();
      expect(await repository.hasSeenFavoriteTeamPrompt(), isTrue);
    });
  });

  group('social profile completion', () {
    test(
      'defaults to not-completed and can be marked completed once',
      () async {
        expect(
          await repository.hasCompletedProfileAfterSocialSignIn(),
          isFalse,
        );
        await repository.markProfileCompletedAfterSocialSignIn();
        expect(await repository.hasCompletedProfileAfterSocialSignIn(), isTrue);
      },
    );
  });

  group('interests prompt', () {
    test('defaults to not-seen and can be marked seen once', () async {
      expect(await repository.hasSeenInterestsPrompt(), isFalse);
      await repository.markInterestsPromptSeen();
      expect(await repository.hasSeenInterestsPrompt(), isTrue);
    });
  });

  group('interests', () {
    test('defaults to an empty set', () async {
      expect(await repository.getSelectedInterestIds(), isEmpty);
    });

    test('round-trips a set of interest ids', () async {
      await repository.setSelectedInterestIds({'super_lig', 'premier_league'});
      expect(await repository.getSelectedInterestIds(), {
        'super_lig',
        'premier_league',
      });
    });

    test('skipping interests (empty set) is a valid, distinct state', () async {
      await repository.setSelectedInterestIds({'super_lig'});
      await repository.setSelectedInterestIds({});
      expect(await repository.getSelectedInterestIds(), isEmpty);
    });
  });

  group('tutorial progress', () {
    test('defaults to step 0, not finished', () async {
      final progress = await repository.getTutorialProgress();
      expect(progress.currentStepIndex, 0);
      expect(progress.isFinished, isFalse);
    });

    test('persists progress through steps', () async {
      await repository.updateTutorialProgress(
        const TutorialProgress(currentStepIndex: 3),
      );
      expect((await repository.getTutorialProgress()).currentStepIndex, 3);
    });

    test('marks completion distinct from skip', () async {
      await repository.updateTutorialProgress(
        const TutorialProgress(completed: true),
      );
      expect((await repository.getTutorialProgress()).completed, isTrue);
      expect((await repository.getTutorialProgress()).skipped, isFalse);
    });

    test('resetTutorial allows a full replay from settings', () async {
      await repository.updateTutorialProgress(
        const TutorialProgress(currentStepIndex: 9, completed: true),
      );
      await repository.resetTutorial();
      final progress = await repository.getTutorialProgress();
      expect(progress.currentStepIndex, 0);
      expect(progress.completed, isFalse);
    });
  });

  group('InterestCatalog', () {
    test('matches the 14 interests from the product spec', () {
      expect(InterestCatalog.defaults, hasLength(14));
      expect(InterestCatalog.defaults.map((i) => i.id).toSet().length, 14);
    });
  });

  group('tutorial version', () {
    test('defaults to null (never seen any version)', () async {
      expect(await repository.getLastSeenTutorialVersion(), isNull);
    });

    test('round-trips a version number', () async {
      await repository.setLastSeenTutorialVersion(kCurrentTutorialVersion);
      expect(
        await repository.getLastSeenTutorialVersion(),
        kCurrentTutorialVersion,
      );
    });

    test('a newer version can overwrite an older stored one', () async {
      await repository.setLastSeenTutorialVersion(1);
      await repository.setLastSeenTutorialVersion(2);
      expect(await repository.getLastSeenTutorialVersion(), 2);
    });
  });
}
