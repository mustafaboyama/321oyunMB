import 'package:equatable/equatable.dart';

enum BadgeRarity { common, rare, epic, legendary }

final class Achievement extends Equatable {
  const Achievement({
    required this.id,
    required this.category,
    required this.targetValue,
  });

  final String id;
  final String category;

  /// The value a player's tracked stat must reach to unlock this
  /// achievement (e.g. "play 50 matches"). Display text is a localization
  /// concern resolved by `id` in the app, not stored here.
  final int targetValue;

  @override
  List<Object?> get props => [id, category, targetValue];
}

final class AchievementProgress extends Equatable {
  const AchievementProgress({
    required this.achievementId,
    required this.userId,
    required this.currentValue,
  });

  final String achievementId;
  final String userId;
  final int currentValue;

  @override
  List<Object?> get props => [achievementId, userId, currentValue];
}

final class Badge extends Equatable {
  const Badge({required this.id, required this.rarity, required this.category});

  final String id;
  final BadgeRarity rarity;
  final String category;

  @override
  List<Object?> get props => [id, rarity, category];
}

final class BadgeAward extends Equatable {
  const BadgeAward({
    required this.badgeId,
    required this.userId,
    required this.awardedAt,
    this.awardedByAdminId,
    this.revoked = false,
  });

  final String badgeId;
  final String userId;
  final DateTime awardedAt;

  /// Non-null if an admin granted this badge manually (spec §23:
  /// "Admin-granted badges").
  final String? awardedByAdminId;
  final bool revoked;

  @override
  List<Object?> get props => [
    badgeId,
    userId,
    awardedAt,
    awardedByAdminId,
    revoked,
  ];
}
