import '../entities/achievement_entities.dart';

/// Immutable snapshot of the stats an [AchievementRuleEngine] evaluates
/// against. Deliberately a flat map rather than depending on
/// `profile_domain`'s `Profile` — the engine should not need to know
/// where a stat came from.
final class AchievementEvaluationContext {
  const AchievementEvaluationContext({
    required this.userId,
    required this.statValues,
  });

  final String userId;
  final Map<String, int> statValues;
}

/// Achievement unlock rules must be evaluated outside UI widgets (spec
/// §23). No implementation exists yet — this interface is the extension
/// point a future rule engine (e.g. threshold-based, composite, or
/// server-driven) will implement.
abstract interface class AchievementRuleEngine {
  /// Returns every [Achievement] whose condition is newly satisfied by
  /// [context] and not already in [alreadyUnlockedIds].
  List<Achievement> evaluate({
    required AchievementEvaluationContext context,
    required List<Achievement> candidates,
    required Set<String> alreadyUnlockedIds,
  });
}

/// Reference implementation: unlocks an achievement when
/// `statValues[achievement.category] >= achievement.targetValue`. Provided
/// so the interface is exercisable in development — a production rule
/// engine may support more complex composite conditions.
final class ThresholdAchievementRuleEngine implements AchievementRuleEngine {
  const ThresholdAchievementRuleEngine();

  @override
  List<Achievement> evaluate({
    required AchievementEvaluationContext context,
    required List<Achievement> candidates,
    required Set<String> alreadyUnlockedIds,
  }) {
    return candidates.where((achievement) {
      if (alreadyUnlockedIds.contains(achievement.id)) return false;
      final value = context.statValues[achievement.category] ?? 0;
      return value >= achievement.targetValue;
    }).toList();
  }
}
