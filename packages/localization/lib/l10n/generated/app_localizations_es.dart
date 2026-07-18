// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => '3 2 1!';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonOk => 'OK';

  @override
  String get commonSave => 'Save';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonNext => 'Next';

  @override
  String get commonBack => 'Back';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonComingSoon => 'Coming soon';

  @override
  String get commonPreview => 'Preview';

  @override
  String get commonRemove => 'Remove';

  @override
  String get commonChange => 'Change';

  @override
  String get commonDone => 'Done';

  @override
  String get errorNetwork =>
      'Couldn\'t reach the network. Check your connection and try again.';

  @override
  String get errorOffline =>
      'You\'re offline. Some features aren\'t available right now.';

  @override
  String get errorAuth =>
      'We couldn\'t sign you in. Please check your details and try again.';

  @override
  String get errorValidation => 'Please check the highlighted fields.';

  @override
  String get errorAuthorization => 'You don\'t have permission to do that.';

  @override
  String get errorNotFound => 'We couldn\'t find what you were looking for.';

  @override
  String get errorConflict => 'That\'s already taken. Try something else.';

  @override
  String get errorRateLimit =>
      'You\'re doing that too fast. Please wait a moment.';

  @override
  String get errorServer =>
      'Something went wrong on our end. Please try again.';

  @override
  String get errorUnknown => 'Something unexpected happened. Please try again.';

  @override
  String get languagePopupTitle => 'Choose your language';

  @override
  String get languagePopupSubtitle =>
      'You can change this anytime in Settings.';

  @override
  String get languagePopupConfirm => 'Continue';

  @override
  String get welcomeTitle => 'Football trivia, three rounds at a time';

  @override
  String get welcomeSubtitle =>
      'Test your football knowledge with quick, sharp mini-games.';

  @override
  String get welcomeContinueAsGuest => 'Continue as guest';

  @override
  String get welcomeSignIn => 'Sign in';

  @override
  String get welcomeRegister => 'Create account';

  @override
  String get authGateTitle => 'Create an account to continue';

  @override
  String get authGateBody =>
      'Guest browsing doesn\'t save progress or unlock online play. Register to keep your stats and play online.';

  @override
  String get authGateRegister => 'Register';

  @override
  String get authGateSignIn => 'Sign in';

  @override
  String get authGateCancel => 'Not now';

  @override
  String get authIdentifierLabel => 'Email or username';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authSignInSubmit => 'Sign in';

  @override
  String get authSignInWithGoogle => 'Continue with Google';

  @override
  String get authSignInWithApple => 'Continue with Apple';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authResetPasswordSent =>
      'If that email exists, we\'ve sent a reset link.';

  @override
  String get registerTitle => 'Create your account';

  @override
  String get registerEmailLabel => 'Email';

  @override
  String get registerPasswordLabel => 'Password';

  @override
  String get registerPasswordConfirmLabel => 'Confirm password';

  @override
  String get registerUsernameLabel => 'Username';

  @override
  String get registerUsernameHelper =>
      '3–20 characters: letters, numbers, periods, underscores.';

  @override
  String get registerDisplayNameLabel => 'Display name';

  @override
  String get registerDateOfBirthLabel => 'Date of birth';

  @override
  String get registerCountryLabel => 'Country';

  @override
  String get registerTermsLabel => 'I accept the Terms of Service';

  @override
  String get registerPrivacyLabel => 'I acknowledge the Privacy Policy';

  @override
  String get registerMarketingTitle => 'Marketing communications';

  @override
  String get registerMarketingAllow => 'Allow marketing communications';

  @override
  String get registerMarketingDeny => 'Do not allow marketing communications';

  @override
  String get registerSubmit => 'Create account';

  @override
  String get registerCompleteProfileTitle => 'Finish setting up your account';

  @override
  String get registerCompleteProfileBody =>
      'We just need a few more details before you continue.';

  @override
  String get validationEmailInvalid => 'Enter a valid email address.';

  @override
  String get validationPasswordTooShort =>
      'Password must be at least 8 characters.';

  @override
  String get validationPasswordsDontMatch => 'Passwords don\'t match.';

  @override
  String get validationUsernameLength => 'Username must be 3–20 characters.';

  @override
  String get validationUsernameCharacters =>
      'Only letters, numbers, periods and underscores are allowed.';

  @override
  String get validationUsernameEdgePeriod =>
      'Username can\'t start or end with a period.';

  @override
  String get validationUsernameConsecutivePeriods =>
      'Username can\'t contain consecutive periods.';

  @override
  String get validationUsernameTaken => 'That username is already taken.';

  @override
  String get validationUsernameReserved => 'That username isn\'t available.';

  @override
  String get validationDisplayNameRequired => 'Enter a display name.';

  @override
  String get validationDateOfBirthFuture =>
      'Date of birth can\'t be in the future.';

  @override
  String get validationDateOfBirthInvalid => 'Enter a valid date of birth.';

  @override
  String get validationTermsRequired => 'You must accept the Terms of Service.';

  @override
  String get validationPrivacyRequired =>
      'You must acknowledge the Privacy Policy.';

  @override
  String get validationMarketingRequired =>
      'Choose a marketing communications preference.';

  @override
  String get validationRequired => 'This field is required.';

  @override
  String get verificationReminderTitle => 'Verify your email';

  @override
  String get verificationReminderBody =>
      'We sent a verification link to your email address.';

  @override
  String get verificationReminderResend => 'Resend email';

  @override
  String get verificationReminderDismiss => 'Dismiss';

  @override
  String get verificationStatusVerified => 'Verified';

  @override
  String get verificationStatusUnverified => 'Not verified';

  @override
  String get favoriteTeamTitle => 'Pick a favorite team';

  @override
  String get favoriteTeamSubtitle =>
      'Optional — you can change this anytime in your profile.';

  @override
  String get favoriteTeamSearchHint => 'Search teams';

  @override
  String get favoriteTeamSkip => 'Skip for now';

  @override
  String get favoriteTeamNone => 'No favorite team';

  @override
  String get interestsTitle => 'What are you into?';

  @override
  String get interestsSubtitle => 'Optional — pick as many as you like.';

  @override
  String get interestsSkip => 'Skip for now';

  @override
  String tutorialProgress(int step, int total) {
    return '$step / $total';
  }

  @override
  String get tutorialSkip => 'Skip tutorial';

  @override
  String get tutorialStep1Title => 'Welcome to the catalogue';

  @override
  String get tutorialStep1Body =>
      'This is your home screen — every game mode lives here.';

  @override
  String get tutorialStep2Title => 'Pick a game';

  @override
  String get tutorialStep2Body =>
      'Tap any game card to see what it\'s about before you play.';

  @override
  String get tutorialStep3Title => 'Play solo';

  @override
  String get tutorialStep3Body =>
      'Single-player games are quick rounds — sign in to save your results.';

  @override
  String get tutorialStep4Title => 'Online challenges';

  @override
  String get tutorialStep4Body =>
      '1v1 and room matches are coming soon — this is a preview of what\'s ahead.';

  @override
  String get tutorialStep5Title => 'Your profile';

  @override
  String get tutorialStep5Body =>
      'Your public Player ID lives here — share it with friends instead of your username.';

  @override
  String get tutorialStep6Title => 'Friends';

  @override
  String get tutorialStep6Body =>
      'Add friends by username or Player ID once the social features launch.';

  @override
  String get tutorialStep7Title => 'Leaderboards';

  @override
  String get tutorialStep7Body =>
      'Compare your rating with friends, your country, and the world.';

  @override
  String get tutorialStep8Title => 'Achievements & badges';

  @override
  String get tutorialStep8Body =>
      'Unlock badges as you play and show off your favorites.';

  @override
  String get tutorialStep9Title => 'Notifications';

  @override
  String get tutorialStep9Body =>
      'Announcements and messages will show up here.';

  @override
  String get tutorialStep10Title => 'Settings';

  @override
  String get tutorialStep10Body =>
      'Change your language, replay this tutorial, or manage your account anytime.';

  @override
  String get tutorialReplay => 'Replay tutorial';

  @override
  String get navHome => 'Home';

  @override
  String get navGames => 'Games';

  @override
  String get navOnline => 'Online';

  @override
  String get navLeaderboard => 'Leaderboard';

  @override
  String get navProfile => 'Profile';

  @override
  String get navSettings => 'Settings';

  @override
  String homeWelcomeTitle(String name) {
    return 'Welcome back, $name';
  }

  @override
  String get homeWelcomeGuestTitle => 'Welcome';

  @override
  String get homeContinuePlaying => 'Continue playing';

  @override
  String get homeFeaturedGame => 'Featured game';

  @override
  String get homeSinglePlayerGames => 'Single-player games';

  @override
  String get homeOnlineChallenges => 'Online challenges';

  @override
  String get homeDailyChallenge => 'Daily challenge';

  @override
  String get homeTournamentPreview => 'Tournaments';

  @override
  String get homeFriendsActivity => 'Friends activity';

  @override
  String get homeLeaderboardPreview => 'Leaderboard';

  @override
  String get homeAnnouncements => 'News & announcements';

  @override
  String get homeGuestCta =>
      'Create an account to save your progress and play online.';

  @override
  String get gameCatalogTitle => 'Games';

  @override
  String get gameStatusPlayable => 'Play now';

  @override
  String get gameStatusPreview => 'Preview';

  @override
  String get gameTransferDetectiveTitle => 'Transfer Detective';

  @override
  String get gameTransferDetectiveDescription =>
      'Put a player\'s career teams in chronological order.';

  @override
  String get gameOneClubPlayersTitle => 'One-Club Players';

  @override
  String get gameOneClubPlayersDescription =>
      'Fast yes/no calls before the clock runs out.';

  @override
  String oneClubPromptEntireCareer(String name) {
    return 'Did $name spend their entire career at one club?';
  }

  @override
  String oneClubPromptMoreThanTenYears(String name) {
    return 'Did $name play professionally for more than ten years?';
  }

  @override
  String get commonYes => 'Yes';

  @override
  String get commonNo => 'No';

  @override
  String get gameCareerBreakpointTitle => 'Career Breakpoint';

  @override
  String get gameCareerBreakpointDescription =>
      'Estimate a player\'s career numbers as closely as you can.';

  @override
  String careerBreakpointPrompt(String statLabel, String name) {
    return 'How many career $statLabel does $name have?';
  }

  @override
  String get careerBreakpointStatAppearances => 'appearances';

  @override
  String get careerBreakpointStatGoals => 'goals';

  @override
  String get careerBreakpointStatAssists => 'assists';

  @override
  String get careerBreakpointGuessLabel => 'Your guess';

  @override
  String get careerBreakpointSubmit => 'Submit guess';

  @override
  String careerBreakpointCorrectValue(int value) {
    return 'Correct answer: $value';
  }

  @override
  String get gameCareerRouteTitle => 'Transfer Chain';

  @override
  String get gameCareerRouteDescription =>
      'Connect two players through their team history.';

  @override
  String get gameKnowTheValueTitle => 'Know the Value';

  @override
  String get gameKnowTheValueDescription =>
      'Estimate a player\'s historical market value.';

  @override
  String get gameMarketTurbulenceTitle => 'Market Turbulence';

  @override
  String get gameMarketTurbulenceDescription =>
      'Call whether a player\'s value went up or down.';

  @override
  String get gameFormationMasterTitle => 'Formation Master';

  @override
  String get gameFormationMasterDescription =>
      'Fill in the missing players from a famous lineup.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profilePlayerId => 'Player ID';

  @override
  String get profileEditDisplayName => 'Edit display name';

  @override
  String get profileFavoriteTeam => 'Favorite team';

  @override
  String get profileCountry => 'Country';

  @override
  String get profileLanguage => 'Language';

  @override
  String profileMemberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get profileStatsMatches => 'Matches';

  @override
  String get profileStatsWins => 'Wins';

  @override
  String get profileStatsLosses => 'Losses';

  @override
  String get profileStatsDraws => 'Draws';

  @override
  String get profileStatsWinRate => 'Win rate';

  @override
  String get profileStatsRating => 'Rating';

  @override
  String get profileBadgesTitle => 'Badges';

  @override
  String get profileMatchHistoryTitle => 'Match history';

  @override
  String get profileFriendsTitle => 'Friends';

  @override
  String get profileClanTitle => 'Clan';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsReplayTutorial => 'Replay tutorial';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsSignOut => 'Sign out';

  @override
  String get settingsPrivacyPolicy => 'Privacy policy';

  @override
  String get settingsTermsOfService => 'Terms of service';

  @override
  String get guestModeLabel => 'Guest';
}

/// The translations for Spanish Castilian, as used in Argentina (`es_AR`).
class AppLocalizationsEsAr extends AppLocalizationsEs {
  AppLocalizationsEsAr() : super('es_AR');
}
