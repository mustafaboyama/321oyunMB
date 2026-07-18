import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('es', 'AR'),
    Locale('fr'),
    Locale('hi'),
    Locale('it'),
    Locale('ja'),
    Locale('pt'),
    Locale('pt', 'BR'),
    Locale('ru'),
    Locale('tr'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
  ];

  /// Product working title, shown on the splash screen.
  ///
  /// In en, this message translates to:
  /// **'3 2 1!'**
  String get appName;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get commonOk;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get commonSkip;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get commonLoading;

  /// No description provided for @commonComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get commonComingSoon;

  /// No description provided for @commonPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get commonPreview;

  /// No description provided for @commonRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// No description provided for @commonChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get commonChange;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the network. Check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Some features aren\'t available right now.'**
  String get errorOffline;

  /// No description provided for @errorAuth.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t sign you in. Please check your details and try again.'**
  String get errorAuth;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Please check the highlighted fields.'**
  String get errorValidation;

  /// No description provided for @errorAuthorization.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do that.'**
  String get errorAuthorization;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find what you were looking for.'**
  String get errorNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'That\'s already taken. Try something else.'**
  String get errorConflict;

  /// No description provided for @errorRateLimit.
  ///
  /// In en, this message translates to:
  /// **'You\'re doing that too fast. Please wait a moment.'**
  String get errorRateLimit;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our end. Please try again.'**
  String get errorServer;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something unexpected happened. Please try again.'**
  String get errorUnknown;

  /// No description provided for @languagePopupTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get languagePopupTitle;

  /// No description provided for @languagePopupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can change this anytime in Settings.'**
  String get languagePopupSubtitle;

  /// No description provided for @languagePopupConfirm.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get languagePopupConfirm;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Football trivia, three rounds at a time'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Test your football knowledge with quick, sharp mini-games.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeContinueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get welcomeContinueAsGuest;

  /// No description provided for @welcomeSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get welcomeSignIn;

  /// No description provided for @welcomeRegister.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get welcomeRegister;

  /// No description provided for @authGateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account to continue'**
  String get authGateTitle;

  /// No description provided for @authGateBody.
  ///
  /// In en, this message translates to:
  /// **'Guest browsing doesn\'t save progress or unlock online play. Register to keep your stats and play online.'**
  String get authGateBody;

  /// No description provided for @authGateRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get authGateRegister;

  /// No description provided for @authGateSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authGateSignIn;

  /// No description provided for @authGateCancel.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get authGateCancel;

  /// No description provided for @authIdentifierLabel.
  ///
  /// In en, this message translates to:
  /// **'Email or username'**
  String get authIdentifierLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authSignInSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignInSubmit;

  /// No description provided for @authSignInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authSignInWithGoogle;

  /// No description provided for @authSignInWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get authSignInWithApple;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authResetPasswordSent.
  ///
  /// In en, this message translates to:
  /// **'If that email exists, we\'ve sent a reset link.'**
  String get authResetPasswordSent;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get registerTitle;

  /// No description provided for @registerEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get registerEmailLabel;

  /// No description provided for @registerPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get registerPasswordLabel;

  /// No description provided for @registerPasswordConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get registerPasswordConfirmLabel;

  /// No description provided for @registerUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get registerUsernameLabel;

  /// No description provided for @registerUsernameHelper.
  ///
  /// In en, this message translates to:
  /// **'3–20 characters: letters, numbers, periods, underscores.'**
  String get registerUsernameHelper;

  /// No description provided for @registerDisplayNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get registerDisplayNameLabel;

  /// No description provided for @registerDateOfBirthLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get registerDateOfBirthLabel;

  /// No description provided for @registerCountryLabel.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get registerCountryLabel;

  /// No description provided for @registerTermsLabel.
  ///
  /// In en, this message translates to:
  /// **'I accept the Terms of Service'**
  String get registerTermsLabel;

  /// No description provided for @registerPrivacyLabel.
  ///
  /// In en, this message translates to:
  /// **'I acknowledge the Privacy Policy'**
  String get registerPrivacyLabel;

  /// No description provided for @registerMarketingTitle.
  ///
  /// In en, this message translates to:
  /// **'Marketing communications'**
  String get registerMarketingTitle;

  /// No description provided for @registerMarketingAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow marketing communications'**
  String get registerMarketingAllow;

  /// No description provided for @registerMarketingDeny.
  ///
  /// In en, this message translates to:
  /// **'Do not allow marketing communications'**
  String get registerMarketingDeny;

  /// No description provided for @registerSubmit.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerSubmit;

  /// No description provided for @registerCompleteProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish setting up your account'**
  String get registerCompleteProfileTitle;

  /// No description provided for @registerCompleteProfileBody.
  ///
  /// In en, this message translates to:
  /// **'We just need a few more details before you continue.'**
  String get registerCompleteProfileBody;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get validationEmailInvalid;

  /// No description provided for @validationPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get validationPasswordTooShort;

  /// No description provided for @validationPasswordsDontMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match.'**
  String get validationPasswordsDontMatch;

  /// No description provided for @validationUsernameLength.
  ///
  /// In en, this message translates to:
  /// **'Username must be 3–20 characters.'**
  String get validationUsernameLength;

  /// No description provided for @validationUsernameCharacters.
  ///
  /// In en, this message translates to:
  /// **'Only letters, numbers, periods and underscores are allowed.'**
  String get validationUsernameCharacters;

  /// No description provided for @validationUsernameEdgePeriod.
  ///
  /// In en, this message translates to:
  /// **'Username can\'t start or end with a period.'**
  String get validationUsernameEdgePeriod;

  /// No description provided for @validationUsernameConsecutivePeriods.
  ///
  /// In en, this message translates to:
  /// **'Username can\'t contain consecutive periods.'**
  String get validationUsernameConsecutivePeriods;

  /// No description provided for @validationUsernameTaken.
  ///
  /// In en, this message translates to:
  /// **'That username is already taken.'**
  String get validationUsernameTaken;

  /// No description provided for @validationUsernameReserved.
  ///
  /// In en, this message translates to:
  /// **'That username isn\'t available.'**
  String get validationUsernameReserved;

  /// No description provided for @validationDisplayNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a display name.'**
  String get validationDisplayNameRequired;

  /// No description provided for @validationDateOfBirthFuture.
  ///
  /// In en, this message translates to:
  /// **'Date of birth can\'t be in the future.'**
  String get validationDateOfBirthFuture;

  /// No description provided for @validationDateOfBirthInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid date of birth.'**
  String get validationDateOfBirthInvalid;

  /// No description provided for @validationTermsRequired.
  ///
  /// In en, this message translates to:
  /// **'You must accept the Terms of Service.'**
  String get validationTermsRequired;

  /// No description provided for @validationPrivacyRequired.
  ///
  /// In en, this message translates to:
  /// **'You must acknowledge the Privacy Policy.'**
  String get validationPrivacyRequired;

  /// No description provided for @validationMarketingRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a marketing communications preference.'**
  String get validationMarketingRequired;

  /// No description provided for @validationRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get validationRequired;

  /// No description provided for @verificationReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get verificationReminderTitle;

  /// No description provided for @verificationReminderBody.
  ///
  /// In en, this message translates to:
  /// **'We sent a verification link to your email address.'**
  String get verificationReminderBody;

  /// No description provided for @verificationReminderResend.
  ///
  /// In en, this message translates to:
  /// **'Resend email'**
  String get verificationReminderResend;

  /// No description provided for @verificationReminderDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get verificationReminderDismiss;

  /// No description provided for @verificationStatusVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verificationStatusVerified;

  /// No description provided for @verificationStatusUnverified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get verificationStatusUnverified;

  /// No description provided for @favoriteTeamTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a favorite team'**
  String get favoriteTeamTitle;

  /// No description provided for @favoriteTeamSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Optional — you can change this anytime in your profile.'**
  String get favoriteTeamSubtitle;

  /// No description provided for @favoriteTeamSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search teams'**
  String get favoriteTeamSearchHint;

  /// No description provided for @favoriteTeamSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get favoriteTeamSkip;

  /// No description provided for @favoriteTeamNone.
  ///
  /// In en, this message translates to:
  /// **'No favorite team'**
  String get favoriteTeamNone;

  /// No description provided for @interestsTitle.
  ///
  /// In en, this message translates to:
  /// **'What are you into?'**
  String get interestsTitle;

  /// No description provided for @interestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Optional — pick as many as you like.'**
  String get interestsSubtitle;

  /// No description provided for @interestsSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get interestsSkip;

  /// No description provided for @tutorialProgress.
  ///
  /// In en, this message translates to:
  /// **'{step} / {total}'**
  String tutorialProgress(int step, int total);

  /// No description provided for @tutorialSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip tutorial'**
  String get tutorialSkip;

  /// No description provided for @tutorialStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the catalogue'**
  String get tutorialStep1Title;

  /// No description provided for @tutorialStep1Body.
  ///
  /// In en, this message translates to:
  /// **'This is your home screen — every game mode lives here.'**
  String get tutorialStep1Body;

  /// No description provided for @tutorialStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Pick a game'**
  String get tutorialStep2Title;

  /// No description provided for @tutorialStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Tap any game card to see what it\'s about before you play.'**
  String get tutorialStep2Body;

  /// No description provided for @tutorialStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Play solo'**
  String get tutorialStep3Title;

  /// No description provided for @tutorialStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Single-player games are quick rounds — sign in to save your results.'**
  String get tutorialStep3Body;

  /// No description provided for @tutorialStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Online challenges'**
  String get tutorialStep4Title;

  /// No description provided for @tutorialStep4Body.
  ///
  /// In en, this message translates to:
  /// **'1v1 and room matches are coming soon — this is a preview of what\'s ahead.'**
  String get tutorialStep4Body;

  /// No description provided for @tutorialStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get tutorialStep5Title;

  /// No description provided for @tutorialStep5Body.
  ///
  /// In en, this message translates to:
  /// **'Your public Player ID lives here — share it with friends instead of your username.'**
  String get tutorialStep5Body;

  /// No description provided for @tutorialStep6Title.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get tutorialStep6Title;

  /// No description provided for @tutorialStep6Body.
  ///
  /// In en, this message translates to:
  /// **'Add friends by username or Player ID once the social features launch.'**
  String get tutorialStep6Body;

  /// No description provided for @tutorialStep7Title.
  ///
  /// In en, this message translates to:
  /// **'Leaderboards'**
  String get tutorialStep7Title;

  /// No description provided for @tutorialStep7Body.
  ///
  /// In en, this message translates to:
  /// **'Compare your rating with friends, your country, and the world.'**
  String get tutorialStep7Body;

  /// No description provided for @tutorialStep8Title.
  ///
  /// In en, this message translates to:
  /// **'Achievements & badges'**
  String get tutorialStep8Title;

  /// No description provided for @tutorialStep8Body.
  ///
  /// In en, this message translates to:
  /// **'Unlock badges as you play and show off your favorites.'**
  String get tutorialStep8Body;

  /// No description provided for @tutorialStep9Title.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get tutorialStep9Title;

  /// No description provided for @tutorialStep9Body.
  ///
  /// In en, this message translates to:
  /// **'Announcements and messages will show up here.'**
  String get tutorialStep9Body;

  /// No description provided for @tutorialStep10Title.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get tutorialStep10Title;

  /// No description provided for @tutorialStep10Body.
  ///
  /// In en, this message translates to:
  /// **'Change your language, replay this tutorial, or manage your account anytime.'**
  String get tutorialStep10Body;

  /// No description provided for @tutorialReplay.
  ///
  /// In en, this message translates to:
  /// **'Replay tutorial'**
  String get tutorialReplay;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navGames.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get navGames;

  /// No description provided for @navOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get navOnline;

  /// No description provided for @navLeaderboard.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get navLeaderboard;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @homeWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}'**
  String homeWelcomeTitle(String name);

  /// No description provided for @homeWelcomeGuestTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get homeWelcomeGuestTitle;

  /// No description provided for @homeContinuePlaying.
  ///
  /// In en, this message translates to:
  /// **'Continue playing'**
  String get homeContinuePlaying;

  /// No description provided for @homeFeaturedGame.
  ///
  /// In en, this message translates to:
  /// **'Featured game'**
  String get homeFeaturedGame;

  /// No description provided for @homeSinglePlayerGames.
  ///
  /// In en, this message translates to:
  /// **'Single-player games'**
  String get homeSinglePlayerGames;

  /// No description provided for @homeOnlineChallenges.
  ///
  /// In en, this message translates to:
  /// **'Online challenges'**
  String get homeOnlineChallenges;

  /// No description provided for @homeDailyChallenge.
  ///
  /// In en, this message translates to:
  /// **'Daily challenge'**
  String get homeDailyChallenge;

  /// No description provided for @homeTournamentPreview.
  ///
  /// In en, this message translates to:
  /// **'Tournaments'**
  String get homeTournamentPreview;

  /// No description provided for @homeFriendsActivity.
  ///
  /// In en, this message translates to:
  /// **'Friends activity'**
  String get homeFriendsActivity;

  /// No description provided for @homeLeaderboardPreview.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get homeLeaderboardPreview;

  /// No description provided for @homeAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'News & announcements'**
  String get homeAnnouncements;

  /// No description provided for @homeGuestCta.
  ///
  /// In en, this message translates to:
  /// **'Create an account to save your progress and play online.'**
  String get homeGuestCta;

  /// No description provided for @gameCatalogTitle.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get gameCatalogTitle;

  /// No description provided for @gameStatusPlayable.
  ///
  /// In en, this message translates to:
  /// **'Play now'**
  String get gameStatusPlayable;

  /// No description provided for @gameStatusPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get gameStatusPreview;

  /// No description provided for @gameTransferDetectiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer Detective'**
  String get gameTransferDetectiveTitle;

  /// No description provided for @gameTransferDetectiveDescription.
  ///
  /// In en, this message translates to:
  /// **'Put a player\'s career teams in chronological order.'**
  String get gameTransferDetectiveDescription;

  /// No description provided for @gameOneClubPlayersTitle.
  ///
  /// In en, this message translates to:
  /// **'One-Club Players'**
  String get gameOneClubPlayersTitle;

  /// No description provided for @gameOneClubPlayersDescription.
  ///
  /// In en, this message translates to:
  /// **'Fast yes/no calls before the clock runs out.'**
  String get gameOneClubPlayersDescription;

  /// No description provided for @oneClubPromptEntireCareer.
  ///
  /// In en, this message translates to:
  /// **'Did {name} spend their entire career at one club?'**
  String oneClubPromptEntireCareer(String name);

  /// No description provided for @oneClubPromptMoreThanTenYears.
  ///
  /// In en, this message translates to:
  /// **'Did {name} play professionally for more than ten years?'**
  String oneClubPromptMoreThanTenYears(String name);

  /// No description provided for @commonYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get commonYes;

  /// No description provided for @commonNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get commonNo;

  /// No description provided for @gameCareerBreakpointTitle.
  ///
  /// In en, this message translates to:
  /// **'Career Breakpoint'**
  String get gameCareerBreakpointTitle;

  /// No description provided for @gameCareerBreakpointDescription.
  ///
  /// In en, this message translates to:
  /// **'Estimate a player\'s career numbers as closely as you can.'**
  String get gameCareerBreakpointDescription;

  /// No description provided for @careerBreakpointPrompt.
  ///
  /// In en, this message translates to:
  /// **'How many career {statLabel} does {name} have?'**
  String careerBreakpointPrompt(String statLabel, String name);

  /// No description provided for @careerBreakpointStatAppearances.
  ///
  /// In en, this message translates to:
  /// **'appearances'**
  String get careerBreakpointStatAppearances;

  /// No description provided for @careerBreakpointStatGoals.
  ///
  /// In en, this message translates to:
  /// **'goals'**
  String get careerBreakpointStatGoals;

  /// No description provided for @careerBreakpointStatAssists.
  ///
  /// In en, this message translates to:
  /// **'assists'**
  String get careerBreakpointStatAssists;

  /// No description provided for @careerBreakpointGuessLabel.
  ///
  /// In en, this message translates to:
  /// **'Your guess'**
  String get careerBreakpointGuessLabel;

  /// No description provided for @careerBreakpointSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit guess'**
  String get careerBreakpointSubmit;

  /// No description provided for @careerBreakpointCorrectValue.
  ///
  /// In en, this message translates to:
  /// **'Correct answer: {value}'**
  String careerBreakpointCorrectValue(int value);

  /// No description provided for @gameCareerRouteTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer Chain'**
  String get gameCareerRouteTitle;

  /// No description provided for @gameCareerRouteDescription.
  ///
  /// In en, this message translates to:
  /// **'Connect two players through their team history.'**
  String get gameCareerRouteDescription;

  /// No description provided for @gameKnowTheValueTitle.
  ///
  /// In en, this message translates to:
  /// **'Know the Value'**
  String get gameKnowTheValueTitle;

  /// No description provided for @gameKnowTheValueDescription.
  ///
  /// In en, this message translates to:
  /// **'Estimate a player\'s historical market value.'**
  String get gameKnowTheValueDescription;

  /// No description provided for @gameMarketTurbulenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Market Turbulence'**
  String get gameMarketTurbulenceTitle;

  /// No description provided for @gameMarketTurbulenceDescription.
  ///
  /// In en, this message translates to:
  /// **'Call whether a player\'s value went up or down.'**
  String get gameMarketTurbulenceDescription;

  /// No description provided for @gameFormationMasterTitle.
  ///
  /// In en, this message translates to:
  /// **'Formation Master'**
  String get gameFormationMasterTitle;

  /// No description provided for @gameFormationMasterDescription.
  ///
  /// In en, this message translates to:
  /// **'Fill in the missing players from a famous lineup.'**
  String get gameFormationMasterDescription;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profilePlayerId.
  ///
  /// In en, this message translates to:
  /// **'Player ID'**
  String get profilePlayerId;

  /// No description provided for @profileEditDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Edit display name'**
  String get profileEditDisplayName;

  /// No description provided for @profileFavoriteTeam.
  ///
  /// In en, this message translates to:
  /// **'Favorite team'**
  String get profileFavoriteTeam;

  /// No description provided for @profileCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get profileCountry;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileMemberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since {date}'**
  String profileMemberSince(String date);

  /// No description provided for @profileStatsMatches.
  ///
  /// In en, this message translates to:
  /// **'Matches'**
  String get profileStatsMatches;

  /// No description provided for @profileStatsWins.
  ///
  /// In en, this message translates to:
  /// **'Wins'**
  String get profileStatsWins;

  /// No description provided for @profileStatsLosses.
  ///
  /// In en, this message translates to:
  /// **'Losses'**
  String get profileStatsLosses;

  /// No description provided for @profileStatsDraws.
  ///
  /// In en, this message translates to:
  /// **'Draws'**
  String get profileStatsDraws;

  /// No description provided for @profileStatsWinRate.
  ///
  /// In en, this message translates to:
  /// **'Win rate'**
  String get profileStatsWinRate;

  /// No description provided for @profileStatsRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get profileStatsRating;

  /// No description provided for @profileBadgesTitle.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get profileBadgesTitle;

  /// No description provided for @profileMatchHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Match history'**
  String get profileMatchHistoryTitle;

  /// No description provided for @profileFriendsTitle.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get profileFriendsTitle;

  /// No description provided for @profileClanTitle.
  ///
  /// In en, this message translates to:
  /// **'Clan'**
  String get profileClanTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsReplayTutorial.
  ///
  /// In en, this message translates to:
  /// **'Replay tutorial'**
  String get settingsReplayTutorial;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsSignOut;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsTermsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get settingsTermsOfService;

  /// No description provided for @guestModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get guestModeLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'hi',
    'it',
    'ja',
    'pt',
    'ru',
    'tr',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hans':
            return AppLocalizationsZhHans();
        }
        break;
      }
  }

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'es':
      {
        switch (locale.countryCode) {
          case 'AR':
            return AppLocalizationsEsAr();
        }
        break;
      }
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return AppLocalizationsPtBr();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
