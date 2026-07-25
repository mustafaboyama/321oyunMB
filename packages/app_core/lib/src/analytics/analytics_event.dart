import 'package:equatable/equatable.dart';

import 'analytics_event_name.dart';

/// Property keys that must never appear in an [AnalyticsEvent.properties]
/// map, regardless of provider. Checked by [AnalyticsEvent.validate] and
/// enforced by every [AnalyticsService] adapter before an event leaves the
/// app (spec §34: "Do not log passwords, authentication tokens, full date
/// of birth, email addresses or private message content").
const Set<String> forbiddenAnalyticsPropertyKeys = {
  'password',
  'passwordConfirmation',
  'authToken',
  'accessToken',
  'refreshToken',
  'dateOfBirth',
  'email',
  'messageContent',
};

/// Throws a [StateError] if [properties] contains any key from
/// [forbiddenAnalyticsPropertyKeys]. Extracted as a standalone function
/// (rather than only a private method on [AnalyticsEvent]) so tests can
/// exercise the denylist directly against arbitrary property maps.
void assertNoForbiddenKeys(String eventName, Map<String, Object?> properties) {
  for (final key in properties.keys) {
    if (forbiddenAnalyticsPropertyKeys.contains(key)) {
      throw StateError(
        'Analytics event "$eventName" contains forbidden property "$key"',
      );
    }
  }
}

/// A single, immutable analytics event. Construct via the named
/// constructors below rather than [AnalyticsEvent.new] directly so every
/// event in the app corresponds to one of the typed factories defined by
/// the product analytics spec.
final class AnalyticsEvent extends Equatable {
  const AnalyticsEvent._(this.name, this.properties);

  final AnalyticsEventName name;
  final Map<String, Object?> properties;

  /// Throws a [StateError] if [properties] contains a forbidden key. Every
  /// [AnalyticsService] adapter must call this before sending/logging.
  void validate() => assertNoForbiddenKeys(name.name, properties);

  factory AnalyticsEvent.appOpen() =>
      const AnalyticsEvent._(AnalyticsEventName.appOpen, {});

  factory AnalyticsEvent.languageSelected({required String localeTag}) =>
      AnalyticsEvent._(AnalyticsEventName.languageSelected, {
        'localeTag': localeTag,
      });

  factory AnalyticsEvent.guestModeStarted() =>
      const AnalyticsEvent._(AnalyticsEventName.guestModeStarted, {});

  factory AnalyticsEvent.registrationStarted() =>
      const AnalyticsEvent._(AnalyticsEventName.registrationStarted, {});

  factory AnalyticsEvent.registrationCompleted({required String method}) =>
      AnalyticsEvent._(AnalyticsEventName.registrationCompleted, {
        'method': method,
      });

  factory AnalyticsEvent.signInCompleted({required String method}) =>
      AnalyticsEvent._(AnalyticsEventName.signInCompleted, {'method': method});

  factory AnalyticsEvent.emailVerificationReminderViewed() =>
      const AnalyticsEvent._(
        AnalyticsEventName.emailVerificationReminderViewed,
        {},
      );

  factory AnalyticsEvent.tutorialStarted() =>
      const AnalyticsEvent._(AnalyticsEventName.tutorialStarted, {});

  factory AnalyticsEvent.tutorialStepCompleted({
    required int stepIndex,
    required int totalSteps,
  }) => AnalyticsEvent._(AnalyticsEventName.tutorialStepCompleted, {
    'stepIndex': stepIndex,
    'totalSteps': totalSteps,
  });

  factory AnalyticsEvent.tutorialSkipped({required int stepIndex}) =>
      AnalyticsEvent._(AnalyticsEventName.tutorialSkipped, {
        'stepIndex': stepIndex,
      });

  factory AnalyticsEvent.tutorialCompleted() =>
      const AnalyticsEvent._(AnalyticsEventName.tutorialCompleted, {});

  factory AnalyticsEvent.homeViewed() =>
      const AnalyticsEvent._(AnalyticsEventName.homeViewed, {});

  factory AnalyticsEvent.gameCatalogViewed() =>
      const AnalyticsEvent._(AnalyticsEventName.gameCatalogViewed, {});

  factory AnalyticsEvent.gameSelected({required String gameId}) =>
      AnalyticsEvent._(AnalyticsEventName.gameSelected, {'gameId': gameId});

  factory AnalyticsEvent.gameStarted({
    required String gameId,
    required String matchId,
  }) => AnalyticsEvent._(AnalyticsEventName.gameStarted, {
    'gameId': gameId,
    'matchId': matchId,
  });

  factory AnalyticsEvent.questionAnswered({
    required String gameId,
    required String matchId,
    required bool correct,
  }) => AnalyticsEvent._(AnalyticsEventName.questionAnswered, {
    'gameId': gameId,
    'matchId': matchId,
    'correct': correct,
  });

  factory AnalyticsEvent.gameCompleted({
    required String gameId,
    required String matchId,
    required int score,
  }) => AnalyticsEvent._(AnalyticsEventName.gameCompleted, {
    'gameId': gameId,
    'matchId': matchId,
    'score': score,
  });

  factory AnalyticsEvent.gameAbandoned({
    required String gameId,
    required String matchId,
  }) => AnalyticsEvent._(AnalyticsEventName.gameAbandoned, {
    'gameId': gameId,
    'matchId': matchId,
  });

  factory AnalyticsEvent.profileViewed({required bool isOwnProfile}) =>
      AnalyticsEvent._(AnalyticsEventName.profileViewed, {
        'isOwnProfile': isOwnProfile,
      });

  factory AnalyticsEvent.favoriteTeamSelected({required String teamId}) =>
      AnalyticsEvent._(AnalyticsEventName.favoriteTeamSelected, {
        'teamId': teamId,
      });

  factory AnalyticsEvent.emailVerificationRewardGranted({
    required int amount,
  }) => AnalyticsEvent._(AnalyticsEventName.emailVerificationRewardGranted, {
    'amount': amount,
  });

  /// No personal data — [source] is `'automatic'`/`'manual'`
  /// (`DailyGameSource.name`), never a user identifier.
  factory AnalyticsEvent.dailyGameViewed({
    required String gameId,
    required String source,
  }) => AnalyticsEvent._(AnalyticsEventName.dailyGameViewed, {
    'gameId': gameId,
    'source': source,
  });

  factory AnalyticsEvent.playNowTapped({required String gameId}) =>
      AnalyticsEvent._(AnalyticsEventName.playNowTapped, {'gameId': gameId});

  factory AnalyticsEvent.authGateViewed({required String triggerAction}) =>
      AnalyticsEvent._(AnalyticsEventName.authGateViewed, {
        'triggerAction': triggerAction,
      });

  factory AnalyticsEvent.friendInviteStarted() =>
      const AnalyticsEvent._(AnalyticsEventName.friendInviteStarted, {});

  factory AnalyticsEvent.onlineRoomCreated({required String roomId}) =>
      AnalyticsEvent._(AnalyticsEventName.onlineRoomCreated, {
        'roomId': roomId,
      });

  factory AnalyticsEvent.onlineRoomJoined({required String roomId}) =>
      AnalyticsEvent._(AnalyticsEventName.onlineRoomJoined, {'roomId': roomId});

  factory AnalyticsEvent.reportSubmitted({required String category}) =>
      AnalyticsEvent._(AnalyticsEventName.reportSubmitted, {
        'category': category,
      });

  factory AnalyticsEvent.notificationOpened({required String notificationId}) =>
      AnalyticsEvent._(AnalyticsEventName.notificationOpened, {
        'notificationId': notificationId,
      });

  @override
  List<Object?> get props => [name, properties];
}
