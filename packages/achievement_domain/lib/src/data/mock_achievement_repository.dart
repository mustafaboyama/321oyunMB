import '../domain/entities/achievement_entities.dart';
import '../domain/repositories/achievement_repository.dart';

/// DEVELOPMENT-ONLY [AchievementRepository]. Always returns empty
/// progress/awards — no player has actually unlocked anything yet,
/// consistent with `profile_domain`'s empty-by-default badge/achievement
/// lists (see `docs/profile.md`).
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

  final Map<String, List<String>> _showcaseByUserId = {};

  @override
  Future<List<Achievement>> getAllAchievements() async => _catalog;

  @override
  Future<List<AchievementProgress>> getProgress(String userId) async =>
      const [];

  @override
  Future<List<BadgeAward>> getBadgeAwards(String userId) async => const [];

  @override
  Future<List<String>> getBadgeShowcase(String userId) async =>
      _showcaseByUserId[userId] ?? const [];

  @override
  Future<void> setBadgeShowcase({
    required String userId,
    required List<String> badgeIds,
  }) async {
    _showcaseByUserId[userId] = badgeIds;
  }
}
