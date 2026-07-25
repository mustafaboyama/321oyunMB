// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'Üçikibir!';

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
  String get commonShowPassword => 'Show password';

  @override
  String get commonHidePassword => 'Hide password';

  @override
  String get languageSelectorSemanticLabel => 'Change language';

  @override
  String get welcomeTitle => 'Turn your football knowledge into a game.';

  @override
  String get welcomeSubtitle =>
      'Race your friends, complete daily games, and climb the leaderboard.';

  @override
  String get welcomeContinueAsGuest => 'Continue as guest';

  @override
  String get welcomeSignIn => 'Sign in';

  @override
  String get welcomeRegister => 'Create account';

  @override
  String get welcomeShowcaseGameOneName => 'Team Intersection';

  @override
  String get welcomeShowcaseGameTwoName => 'Career Order';

  @override
  String get welcomeShowcaseGameThreeName => 'Guess the Player';

  @override
  String get welcomeShowcaseTimeValue => '60s';

  @override
  String welcomeShowcaseRecordLabel(int value) {
    return 'Best $value';
  }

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
  String get authRememberMe => 'Remember me';

  @override
  String get authBiometricSignIn => 'Sign in with biometrics';

  @override
  String get authBiometricEnablePromptTitle => 'Enable quick sign-in?';

  @override
  String get authBiometricEnablePromptBody =>
      'Use Face ID, Touch ID, or your fingerprint to sign in faster next time, without typing your password.';

  @override
  String get authBiometricEnableConfirm => 'Enable';

  @override
  String get authBiometricEnableDecline => 'Not now';

  @override
  String get authGoogleLogoSemanticLabel => 'Google logo';

  @override
  String get authAppleLogoSemanticLabel => 'Apple logo';

  @override
  String get errorConfiguration =>
      'This sign-in method isn\'t available right now. Please try another option.';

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
  String get registerUsernameChecking => 'Checking…';

  @override
  String get registerUsernameAvailable => 'This username is available.';

  @override
  String get registerDisplayNameLabel => 'Nickname';

  @override
  String get registerCountryLabel => 'Country';

  @override
  String get registerCountrySearchHint => 'Search country';

  @override
  String get registerTermsPrefix => 'I accept the ';

  @override
  String get registerTermsLinkText => 'Terms of Service';

  @override
  String get registerTermsSuffix => '';

  @override
  String get registerPrivacyPrefix => 'I acknowledge the ';

  @override
  String get registerPrivacyLinkText => 'Privacy Policy';

  @override
  String get registerPrivacySuffix => '';

  @override
  String get legalPlaceholderBody => 'This section will be updated later.';

  @override
  String get registerMarketingTitle => 'Marketing communications';

  @override
  String get registerMarketingOptionalLabel => 'Optional';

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
  String get validationUsernameTaken => 'This username is already taken.';

  @override
  String get validationEmailTaken =>
      'An account with this email already exists.';

  @override
  String get validationUsernameReserved => 'That username isn\'t available.';

  @override
  String get validationDisplayNameRequired => 'Enter a nickname.';

  @override
  String get validationTermsRequired => 'You must accept the Terms of Service.';

  @override
  String get validationPrivacyRequired =>
      'You must acknowledge the Privacy Policy.';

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
  String get verificationReminderSent => 'Verification email sent';

  @override
  String get verificationReminderDismiss => 'Dismiss';

  @override
  String get verificationStatusVerified => 'Verified';

  @override
  String get verificationStatusUnverified => 'Not verified';

  @override
  String emailVerificationRewardBody(int count) {
    return 'Verify your email to earn +$count bonus ticket';
  }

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
  String get tutorialStep1Title => 'Welcome home';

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
  String get navTournament => 'Tournament';

  @override
  String get navGames => 'Games';

  @override
  String get navMarket => 'Market';

  @override
  String get navOnline => 'Online';

  @override
  String get navLeaderboard => 'Leaderboard';

  @override
  String get navProfile => 'Profile';

  @override
  String get navSettings => 'Settings';

  @override
  String get homePlayNowButton => 'Play Now';

  @override
  String get homeDailyGameLabel => 'Game of the Day';

  @override
  String get homeDailyGameEmptyTitle => 'No game available';

  @override
  String get homeDailyGameEmptyBody =>
      'There\'s no active game to feature today — check back soon.';

  @override
  String get homeGuestLabel => 'Guest';

  @override
  String get homeInsufficientEnergyTitle => 'Not enough energy';

  @override
  String homeInsufficientEnergyBody(int required, int available) {
    return 'You need $required energy but only have $available.';
  }

  @override
  String homeInsufficientEnergyWatchAd(int amount) {
    return 'Watch ad for +$amount energy';
  }

  @override
  String get homeInsufficientEnergyGoToMarket => 'Go to Market';

  @override
  String homeEnergyNextIn(String time) {
    return 'Next in $time';
  }

  @override
  String homeEnergyFullIn(String time) {
    return 'Full in $time';
  }

  @override
  String get homeEnergyFullLabel => 'Full';

  @override
  String get homeModeUnranked => 'Unranked';

  @override
  String get homeModeRanked => 'Ranked';

  @override
  String get marketTicketsSectionTitle => 'Tickets';

  @override
  String get marketFreeTickets => 'Free today';

  @override
  String get marketPersistentTickets => 'Permanent';

  @override
  String get marketTotalTickets => 'Total';

  @override
  String get marketEarnMoreTitle => 'Earn more';

  @override
  String get marketDailyFreeTicketsBody =>
      '3 free tickets every day at midnight (Europe/Istanbul).';

  @override
  String get marketEmailVerificationBody =>
      'Verify your email for a one-time bonus — see Profile.';

  @override
  String get marketEnergySectionTitle => 'Energy';

  @override
  String get marketPurchaseSectionTitle => 'Buy tickets';

  @override
  String get marketPurchaseComingSoonBody =>
      'Ticket purchases are coming soon — no payment provider is connected yet.';

  @override
  String get marketBuyButton => 'Buy';

  @override
  String marketEnergyPackLabel(int amount) {
    return '$amount Energy';
  }

  @override
  String marketTicketPackLabel(int amount) {
    String _temp0 = intl.Intl.pluralLogic(
      amount,
      locale: localeName,
      other: '$amount Tickets',
      one: '1 Ticket',
    );
    return '$_temp0';
  }

  @override
  String get marketPurchaseNotAvailableMessage =>
      'Purchases aren\'t available in this build yet.';

  @override
  String get marketPurchaseSuccessMessage => 'Purchase complete.';

  @override
  String get marketGoldSectionTitle => 'Gold Membership';

  @override
  String marketGoldActiveLabel(String date) {
    return 'Gold is active until $date';
  }

  @override
  String get marketGoldInactiveLabel => 'Not a Gold member yet';

  @override
  String get marketGoldBenefitEnergyCap => 'Max energy: 20 → 40';

  @override
  String get marketGoldBenefitNoAds => 'Ads removed';

  @override
  String get marketGoldBenefitBadge => 'Gold badge on your profile';

  @override
  String get marketGoldBenefitMore => 'More Gold perks coming soon';

  @override
  String get marketGoldSubscribeButton => 'Subscribe';

  @override
  String get matchLobbySearchingOpponent => 'Searching for an opponent…';

  @override
  String get matchResultWin => 'You won!';

  @override
  String get matchResultLoss => 'You lost';

  @override
  String get matchResultDraw => 'Draw';

  @override
  String matchResultEloChange(String delta) {
    return '$delta Elo';
  }

  @override
  String get matchResultBackToHome => 'Back to Home';

  @override
  String get tournamentComingSoonTitle => 'Tournaments Coming Soon';

  @override
  String get tournamentDescription =>
      'Compete in scheduled tournament brackets for prizes — tracked on your own separate Tournament Elo, never mixed with Ranked matches. Entry will cost tournament tickets once tournaments launch.';

  @override
  String get tournamentTicketsLabel => 'Your tickets';

  @override
  String get tournamentEloLabel => 'Tournament Elo';

  @override
  String profileLevelLabel(int level) {
    return 'Lv. $level';
  }

  @override
  String get rankTierBronze => 'Bronze';

  @override
  String get rankTierSilver => 'Silver';

  @override
  String get rankTierGold => 'Gold';

  @override
  String get rankTierPlatinum => 'Platinum';

  @override
  String get rankTierDiamond => 'Diamond';

  @override
  String get gameCatalogTitle => 'Games';

  @override
  String get gameStatusPlayable => 'Play now';

  @override
  String get gameStatusPreview => 'Preview';

  @override
  String get startCountdownGo => 'GO!';

  @override
  String get gamePlayAgain => 'Play Again';

  @override
  String get practiceModeSheetTitle => 'Choose how to play';

  @override
  String get practiceModeSingleTitle => 'Single Player';

  @override
  String get practiceModeSingleSubtitle =>
      'Practice on your own — play as many rounds as you like.';

  @override
  String get practiceModeHotSeatTitle => 'Same Phone (2 Players)';

  @override
  String practiceModeHotSeatSubtitle(int rounds) {
    return 'Take turns on one phone — best of $rounds rounds wins.';
  }

  @override
  String get practiceModeOnlineTitle => 'Online';

  @override
  String get practiceModeOnlineSubtitle =>
      'Play a random opponent. Costs energy.';

  @override
  String hotSeatPlayerOneTurn(int round, int totalRounds) {
    return 'Player 1\'s turn · Round $round/$totalRounds';
  }

  @override
  String hotSeatPlayerTwoTurn(int round, int totalRounds) {
    return 'Player 2\'s turn · Round $round/$totalRounds';
  }

  @override
  String get hotSeatHandoffTitle => 'Pass the phone';

  @override
  String get hotSeatHandoffBody =>
      'Give the phone to Player 2. They\'ll answer the exact same question.';

  @override
  String get hotSeatHandoffReady => 'I\'m ready';

  @override
  String hotSeatRoundResultTitle(int round, int totalRounds) {
    return 'Round $round/$totalRounds result';
  }

  @override
  String hotSeatPlayerOneScore(int points, int maxPoints) {
    return 'Player 1: $points / $maxPoints';
  }

  @override
  String hotSeatPlayerTwoScore(int points, int maxPoints) {
    return 'Player 2: $points / $maxPoints';
  }

  @override
  String get hotSeatRoundWinnerPlayerOne => 'Player 1 wins this round!';

  @override
  String get hotSeatRoundWinnerPlayerTwo => 'Player 2 wins this round!';

  @override
  String get hotSeatRoundTie => 'This round is a tie';

  @override
  String get hotSeatMatchWinnerPlayerOne => 'Player 1 wins the match!';

  @override
  String get hotSeatMatchWinnerPlayerTwo => 'Player 2 wins the match!';

  @override
  String get hotSeatMatchTie => 'The match is a tie';

  @override
  String hotSeatFinalScore(int playerOnePoints, int playerTwoPoints) {
    return 'Final score: $playerOnePoints - $playerTwoPoints';
  }

  @override
  String get hotSeatBackToGames => 'Back to games';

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
  String get gameTeamIntersectionTitle => 'Club Connections';

  @override
  String get gameTeamIntersectionDescription =>
      'Name a player who played for as many of these 5 clubs as possible.';

  @override
  String get teamIntersectionPrompt =>
      'Which player played for the most of these clubs?';

  @override
  String get teamIntersectionAnswerLabel => 'Player name';

  @override
  String get teamIntersectionSubmit => 'Submit';

  @override
  String teamIntersectionMatchCount(int count) {
    return '$count/5 clubs matched';
  }

  @override
  String get teamIntersectionNoMatch =>
      'That doesn\'t match at least 2 of the clubs shown.';

  @override
  String teamIntersectionBestAnswer(String name, int count) {
    return 'Best known answer: $name ($count/5)';
  }

  @override
  String get gameGuessPlayerTitle => 'Who\'s This Player?';

  @override
  String get gameGuessPlayerDescription =>
      'Guess the footballer from progressively revealed clues.';

  @override
  String get guessPlayerAnswerLabel => 'Player name';

  @override
  String get guessPlayerSubmit => 'Guess';

  @override
  String get guessPlayerRevealNext => 'Reveal next clue (−100)';

  @override
  String get guessPlayerGiveUp => 'Reveal answer';

  @override
  String guessPlayerClueNationality(String value) {
    return 'Nationality: $value';
  }

  @override
  String guessPlayerCluePosition(String value) {
    return 'Position: $value';
  }

  @override
  String guessPlayerClueBirthYear(int value) {
    return 'Born: $value';
  }

  @override
  String guessPlayerClueOneClub(String value) {
    return 'Played for: $value';
  }

  @override
  String guessPlayerClueFullRoute(String value) {
    return 'Full career route: $value';
  }

  @override
  String guessPlayerCorrectAnswer(String name) {
    return 'That\'s $name!';
  }

  @override
  String guessPlayerRevealedAnswer(String name) {
    return 'The answer was $name.';
  }

  @override
  String get gameMissingClubTitle => 'Missing Club';

  @override
  String get gameMissingClubDescription =>
      'Fill in the redacted club in a player\'s career route.';

  @override
  String missingClubPrompt(String name) {
    return 'Which club is missing from $name\'s career?';
  }

  @override
  String get profileTitle => 'Profile';

  @override
  String get profilePlayerId => 'Player ID';

  @override
  String get profileEditDisplayName => 'Edit nickname';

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
  String get profileStatsRankedElo => 'Ranked Elo';

  @override
  String get profileStatsTournamentElo => 'Tournament Elo';

  @override
  String get profileStatsWinPercent => 'Win %';

  @override
  String get profileStatsLossPercent => 'Loss %';

  @override
  String get profileStatsTotalPoints => 'Total points';

  @override
  String get profileBadgesTitle => 'Badges';

  @override
  String get profileMatchHistoryTitle => 'Match history';

  @override
  String get profileFriendsTitle => 'Friends';

  @override
  String get profileClanTitle => 'Clan';

  @override
  String get profileChangeAvatarTitle => 'Change avatar';

  @override
  String get profileAvatarTabUpload => 'Upload photo';

  @override
  String get profileAvatarTabPresets => 'Choose avatar';

  @override
  String get profileAvatarChoosePhotoButton => 'Choose photo';

  @override
  String get profileAvatarInvalidType =>
      'Unsupported file type — use JPG or PNG.';

  @override
  String get profileAvatarTooLarge => 'That image is too large.';

  @override
  String get profileAvatarPickFailed => 'Couldn\'t load that image.';

  @override
  String get profileAvatarSaveButton => 'Save';

  @override
  String get profileBadgeEmptySlot => 'Empty slot';

  @override
  String get profileBadgeChooseSheetTitle => 'Choose a badge';

  @override
  String get profileBadgeNoneEarnedYet => 'You haven\'t earned any badges yet.';

  @override
  String get badgeOneYearPlayer => '1-Year Player';

  @override
  String get badgeFiveYearPlayer => '5-Year Player';

  @override
  String get badgeWinStreak20 => '20-Win Streak';

  @override
  String get badgeMatches100 => '100 Matches';

  @override
  String get badgeFirstTournament => 'First Tournament';

  @override
  String get badgeGoalExpert => 'Goal Expert';

  @override
  String get profileSocialTitle => 'Follow us';

  @override
  String get profileRateUsTitle => 'Enjoying Üçikibir!?';

  @override
  String get profileRateUsBody => 'Rate us and share your review.';

  @override
  String get profileRateUsButton => 'Rate the app';

  @override
  String get profileFooterRights => 'All rights reserved.';

  @override
  String get profileVerifyChooseMethodTitle => 'Verify your account';

  @override
  String get profileVerifyEmailOption => 'Verify email';

  @override
  String get profileVerifyPhoneOption => 'Verify phone number';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeSystem => 'Use system theme';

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
