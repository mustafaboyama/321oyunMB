import '../entities/achievement_entities.dart';

/// Scaffolded-only contract (spec §23). The only implementation is
/// [MockAchievementRepository] — in-memory, development-only.
abstract interface class AchievementRepository {
  Future<List<Achievement>> getAllAchievements();

  Future<List<AchievementProgress>> getProgress(String userId);

  Future<List<BadgeAward>> getBadgeAwards(String userId);

  Future<List<String>> getBadgeShowcase(String userId);

  Future<void> setBadgeShowcase({
    required String userId,
    required List<String> badgeIds,
  });
}
