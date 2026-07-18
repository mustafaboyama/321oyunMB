import 'package:achievement_domain/achievement_domain.dart';
import 'package:test/test.dart';

void main() {
  group('ThresholdAchievementRuleEngine', () {
    const engine = ThresholdAchievementRuleEngine();
    const candidates = [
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
    ];

    test('unlocks an achievement whose threshold is met', () {
      final unlocked = engine.evaluate(
        context: const AchievementEvaluationContext(
          userId: 'u1',
          statValues: {'totalMatches': 15},
        ),
        candidates: candidates,
        alreadyUnlockedIds: const {},
      );
      expect(unlocked.map((a) => a.id), ['play_10_matches']);
    });

    test('does not re-unlock an already-unlocked achievement', () {
      final unlocked = engine.evaluate(
        context: const AchievementEvaluationContext(
          userId: 'u1',
          statValues: {'totalMatches': 15},
        ),
        candidates: candidates,
        alreadyUnlockedIds: const {'play_10_matches'},
      );
      expect(unlocked, isEmpty);
    });

    test('unlocks nothing when no threshold is met', () {
      final unlocked = engine.evaluate(
        context: const AchievementEvaluationContext(
          userId: 'u1',
          statValues: {'totalMatches': 2},
        ),
        candidates: candidates,
        alreadyUnlockedIds: const {},
      );
      expect(unlocked, isEmpty);
    });
  });
}
