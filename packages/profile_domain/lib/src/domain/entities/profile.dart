import 'package:equatable/equatable.dart';
import 'package:shared_models/shared_models.dart';

import 'profile_placeholders.dart';

/// The player profile aggregate (spec §20). Email verification status is
/// intentionally NOT a field here — it belongs to the auth session and the
/// UI reads it from there, so it can never drift out of sync with two
/// copies of the truth (see `docs/profile.md`).
final class Profile extends Equatable {
  const Profile({
    required this.userId,
    required this.playerId,
    required this.username,
    required this.displayName,
    required this.countryCode,
    required this.preferredLocale,
    required this.createdAt,
    this.avatarUrl,
    this.favoriteTeamId,
    this.totalPlayTimeSeconds = 0,
    this.totalMatches = 0,
    this.totalChallenges = 0,
    this.wins = 0,
    this.losses = 0,
    this.draws = 0,
    this.totalPoints = 0,
    this.generalRating = 1000,
    this.perGameRatings = const {},
    this.seasonRatings = const [],
    this.tournamentRatings = const [],
    this.achievements = const [],
    this.badges = const [],
    this.badgeShowcase = const [],
    this.friendsCount = 0,
    this.clan,
    this.matchHistory = const [],
    this.recentActivity = const [],
  });

  final InternalId userId;
  final PlayerId playerId;
  final String username;
  final String displayName;
  final CountryCode countryCode;
  final LocaleTag preferredLocale;
  final DateTime createdAt;

  /// Not populated by any implementation yet — avatars are rendered as
  /// generated initials by `design_system`'s `Avatar` widget until a real
  /// media upload pipeline exists (see `docs/profile.md`).
  final String? avatarUrl;

  /// Internal `football_data` team id, or `null` if none/cleared.
  final String? favoriteTeamId;

  final int totalPlayTimeSeconds;
  final int totalMatches;
  final int totalChallenges;
  final int wins;
  final int losses;
  final int draws;

  /// Cumulative raw in-game score across every settled match (ranked,
  /// unranked, and — once tournaments launch — tournament) — distinct
  /// from Ranked/Tournament Elo, which live in `leaderboard_domain`
  /// instead (see that package's `MatchSettlementRepository`) rather
  /// than as fields here, the same treatment already given to tickets
  /// and energy so this profile can never hold two drifting copies of a
  /// value another package already owns.
  final int totalPoints;
  final int generalRating;
  final Map<String, int> perGameRatings;

  final List<ProfileRatingEntry> seasonRatings;
  final List<ProfileRatingEntry> tournamentRatings;
  final List<ProfileAchievementSummary> achievements;
  final List<ProfileBadgeSummary> badges;
  final List<ProfileBadgeSummary> badgeShowcase;
  final int friendsCount;
  final ClanMembershipSummary? clan;
  final List<ProfileMatchHistoryEntry> matchHistory;
  final List<ProfileActivityEntry> recentActivity;

  double get winRate => totalMatches == 0 ? 0 : wins / totalMatches;

  double get lossRate => totalMatches == 0 ? 0 : losses / totalMatches;

  Profile copyWith({
    String? displayName,
    String? favoriteTeamId,
    bool clearFavoriteTeam = false,
    LocaleTag? preferredLocale,
    int? totalMatches,
    int? wins,
    int? losses,
    int? draws,
    int? totalPoints,
    String? avatarUrl,
  }) => Profile(
    userId: userId,
    playerId: playerId,
    username: username,
    displayName: displayName ?? this.displayName,
    countryCode: countryCode,
    preferredLocale: preferredLocale ?? this.preferredLocale,
    createdAt: createdAt,
    avatarUrl: avatarUrl ?? this.avatarUrl,
    favoriteTeamId: clearFavoriteTeam
        ? null
        : (favoriteTeamId ?? this.favoriteTeamId),
    totalPlayTimeSeconds: totalPlayTimeSeconds,
    totalMatches: totalMatches ?? this.totalMatches,
    totalChallenges: totalChallenges,
    wins: wins ?? this.wins,
    losses: losses ?? this.losses,
    draws: draws ?? this.draws,
    totalPoints: totalPoints ?? this.totalPoints,
    generalRating: generalRating,
    perGameRatings: perGameRatings,
    seasonRatings: seasonRatings,
    tournamentRatings: tournamentRatings,
    achievements: achievements,
    badges: badges,
    badgeShowcase: badgeShowcase,
    friendsCount: friendsCount,
    clan: clan,
    matchHistory: matchHistory,
    recentActivity: recentActivity,
  );

  @override
  List<Object?> get props => [
    userId,
    playerId,
    username,
    displayName,
    countryCode,
    preferredLocale,
    createdAt,
    avatarUrl,
    favoriteTeamId,
    totalPlayTimeSeconds,
    totalMatches,
    totalChallenges,
    wins,
    losses,
    draws,
    totalPoints,
    generalRating,
    perGameRatings,
    seasonRatings,
    tournamentRatings,
    achievements,
    badges,
    badgeShowcase,
    friendsCount,
    clan,
    matchHistory,
    recentActivity,
  ];
}
