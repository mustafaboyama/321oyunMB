import '../entities/achievement_entities.dart';

/// Scaffolded-only contract (spec §23). The only implementation is
/// [MockAchievementRepository] — in-memory, development-only.
abstract interface class AchievementRepository {
  Future<List<Achievement>> getAllAchievements();

  /// The full badge catalog — id/rarity/category only; display text is a
  /// localization concern resolved by `id` in the app (same pattern as
  /// [Achievement], and as `game_catalog.dart`'s `gameCatalogTitle`).
  Future<List<Badge>> getAllBadges();

  Future<List<AchievementProgress>> getProgress(String userId);

  Future<List<BadgeAward>> getBadgeAwards(String userId);

  /// Always exactly 6 entries, `null` for an empty slot — a fixed-position
  /// array (spec: 3 left / 3 right, or 3+3 stacked on narrow screens),
  /// not a compact "just the filled ones" list, so clearing one slot
  /// never shifts the others into different positions.
  Future<List<String?>> getBadgeShowcase(String userId);

  /// [badgeIds] must be exactly 6 entries (`null` = empty slot).
  Future<void> setBadgeShowcase({
    required String userId,
    required List<String?> badgeIds,
  });
}
