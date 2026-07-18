/// Home screen sections as ordered, configurable data (spec §19:
/// "Sections should be independently configurable and easy to reorder").
/// Reordering the app's home screen is a one-line change to this list —
/// no widget code needs to move.
enum HomeSectionType {
  welcomeHeader,
  verificationReminder,
  guestCta,
  announcements,
  continuePlaying,
  featuredGame,
  singlePlayerGames,
  onlineChallenges,
  dailyChallenge,
  tournamentPreview,
  friendsActivity,
  leaderboardPreview,
}

const List<HomeSectionType> defaultHomeSectionOrder = [
  HomeSectionType.welcomeHeader,
  HomeSectionType.verificationReminder,
  HomeSectionType.guestCta,
  HomeSectionType.announcements,
  HomeSectionType.featuredGame,
  HomeSectionType.continuePlaying,
  HomeSectionType.singlePlayerGames,
  HomeSectionType.onlineChallenges,
  HomeSectionType.dailyChallenge,
  HomeSectionType.tournamentPreview,
  HomeSectionType.friendsActivity,
  HomeSectionType.leaderboardPreview,
];
