import '../domain/entities/achievement_entities.dart';
import '../domain/repositories/achievement_repository.dart';

/// DEVELOPMENT-ONLY [AchievementRepository]. Progress stays empty (no
/// real match-history integration yet), but badge awards are seeded
/// deterministically — the same fixed subset for every user, matching
/// `MockProfileRepository.ensureProfile`'s "same mock stats for
/// everyone" convention — so the badge showcase has real earned badges
/// to demonstrate rather than only an empty state.
final class MockAchievementRepository implements AchievementRepository {
  static const List<Achievement> _catalog = [
    Achievement(
      id: 'play_10_matches',
      category: 'totalMatches',
      targetValue: 10,
    ),
    Achievement(
      id: 'play_100_matches',
      category: 'totalMatches',
      targetValue: 100,
    ),
    Achievement(id: 'win_25_matches', category: 'wins', targetValue: 25),
  ];

  static const List<Badge> _badgeCatalog = [
    Badge(id: 'player_1_year', rarity: BadgeRarity.common, category: 'tenure'),
    Badge(id: 'player_5_years', rarity: BadgeRarity.epic, category: 'tenure'),
    Badge(id: 'win_streak_20', rarity: BadgeRarity.rare, category: 'winStreak'),
    Badge(
      id: 'matches_100',
      rarity: BadgeRarity.common,
      category: 'totalMatches',
    ),
    Badge(
      id: 'first_tournament',
      rarity: BadgeRarity.rare,
      category: 'tournament',
    ),
    Badge(
      id: 'goal_expert',
      rarity: BadgeRarity.legendary,
      category: 'special',
    ),
  ];

  static final DateTime _mockAwardedAt = DateTime(2025, 6, 1);
  static const List<String> _mockEarnedBadgeIds = [
    'player_1_year',
    'matches_100',
    'goal_expert',
  ];

  static const List<String?> _emptyShowcase = [
    null,
    null,
    null,
    null,
    null,
    null,
  ];

  final Map<String, List<String?>> _showcaseByUserId = {};

  @override
  Future<List<Achievement>> getAllAchievements() async => _catalog;

  @override
  Future<List<Badge>> getAllBadges() async => _badgeCatalog;

  @override
  Future<List<AchievementProgress>> getProgress(String userId) async =>
      const [];

  @override
  Future<List<BadgeAward>> getBadgeAwards(String userId) async => [
    for (final badgeId in _mockEarnedBadgeIds)
      BadgeAward(badgeId: badgeId, userId: userId, awardedAt: _mockAwardedAt),
  ];

  @override
  Future<List<String?>> getBadgeShowcase(String userId) async =>
      _showcaseByUserId[userId] ?? _emptyShowcase;

  @override
  Future<void> setBadgeShowcase({
    required String userId,
    required List<String?> badgeIds,
  }) async {
    assert(badgeIds.length == 6, 'badgeIds must have exactly 6 slots');
    _showcaseByUserId[userId] = badgeIds;
  }
}
