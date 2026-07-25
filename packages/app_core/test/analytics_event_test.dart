import 'package:app_core/app_core.dart';
import 'package:test/test.dart';

void main() {
  group('AnalyticsEvent.validate', () {
    test('passes for every typed factory event', () {
      final events = [
        AnalyticsEvent.appOpen(),
        AnalyticsEvent.languageSelected(localeTag: 'tr'),
        AnalyticsEvent.guestModeStarted(),
        AnalyticsEvent.registrationStarted(),
        AnalyticsEvent.registrationCompleted(method: 'email'),
        AnalyticsEvent.signInCompleted(method: 'username'),
        AnalyticsEvent.emailVerificationReminderViewed(),
        AnalyticsEvent.tutorialStarted(),
        AnalyticsEvent.tutorialStepCompleted(stepIndex: 1, totalSteps: 10),
        AnalyticsEvent.tutorialSkipped(stepIndex: 3),
        AnalyticsEvent.tutorialCompleted(),
        AnalyticsEvent.homeViewed(),
        AnalyticsEvent.gameCatalogViewed(),
        AnalyticsEvent.gameSelected(gameId: 'transfer_detective'),
        AnalyticsEvent.gameStarted(gameId: 'transfer_detective', matchId: 'm1'),
        AnalyticsEvent.questionAnswered(
          gameId: 'transfer_detective',
          matchId: 'm1',
          correct: true,
        ),
        AnalyticsEvent.gameCompleted(
          gameId: 'transfer_detective',
          matchId: 'm1',
          score: 80,
        ),
        AnalyticsEvent.gameAbandoned(
          gameId: 'transfer_detective',
          matchId: 'm1',
        ),
        AnalyticsEvent.profileViewed(isOwnProfile: true),
        AnalyticsEvent.favoriteTeamSelected(teamId: 't1'),
        AnalyticsEvent.emailVerificationRewardGranted(amount: 1),
        AnalyticsEvent.dailyGameViewed(
          gameId: 'transfer_detective',
          source: 'automatic',
        ),
        AnalyticsEvent.playNowTapped(gameId: 'transfer_detective'),
        AnalyticsEvent.authGateViewed(triggerAction: 'start_game'),
        AnalyticsEvent.friendInviteStarted(),
        AnalyticsEvent.onlineRoomCreated(roomId: 'r1'),
        AnalyticsEvent.onlineRoomJoined(roomId: 'r1'),
        AnalyticsEvent.reportSubmitted(category: 'spam'),
        AnalyticsEvent.notificationOpened(notificationId: 'n1'),
      ];

      for (final event in events) {
        expect(
          event.validate,
          returnsNormally,
          reason: '${event.name} should validate cleanly',
        );
      }
    });
  });

  group('assertNoForbiddenKeys', () {
    test('does not throw when no forbidden keys are present', () {
      expect(
        () => assertNoForbiddenKeys('test_event', {'gameId': 'g1'}),
        returnsNormally,
      );
    });

    for (final forbiddenKey in forbiddenAnalyticsPropertyKeys) {
      test('throws when property map contains "$forbiddenKey"', () {
        expect(
          () => assertNoForbiddenKeys('test_event', {
            forbiddenKey: 'leaked-value',
          }),
          throwsStateError,
        );
      });
    }
  });

  group('DebugConsoleAnalyticsAdapter', () {
    test('does not throw for well-formed events', () {
      const adapter = DebugConsoleAnalyticsAdapter();
      expect(() => adapter.track(AnalyticsEvent.appOpen()), returnsNormally);
    });
  });

  group('NoOpAnalyticsAdapter', () {
    test('discards events without throwing', () {
      const adapter = NoOpAnalyticsAdapter();
      expect(() => adapter.track(AnalyticsEvent.homeViewed()), returnsNormally);
    });
  });
}
