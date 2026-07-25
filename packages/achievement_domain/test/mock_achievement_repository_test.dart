import 'package:achievement_domain/achievement_domain.dart';
import 'package:test/test.dart';

void main() {
  group('getAllBadges', () {
    test('returns the full 6-badge catalog', () async {
      final repository = MockAchievementRepository();
      final badges = await repository.getAllBadges();
      expect(badges, hasLength(6));
      expect(badges.map((b) => b.id).toSet(), {
        'player_1_year',
        'player_5_years',
        'win_streak_20',
        'matches_100',
        'first_tournament',
        'goal_expert',
      });
    });
  });

  group('getBadgeAwards', () {
    test('seeds the same deterministic subset for every user', () async {
      final repository = MockAchievementRepository();
      final awardsA = await repository.getBadgeAwards('user-a');
      final awardsB = await repository.getBadgeAwards('user-b');

      expect(
        awardsA.map((a) => a.badgeId).toSet(),
        awardsB.map((a) => a.badgeId).toSet(),
      );
      expect(awardsA.every((a) => a.userId == 'user-a'), isTrue);
    });

    test('only seeds a subset, not the entire catalog', () async {
      final repository = MockAchievementRepository();
      final badges = await repository.getAllBadges();
      final awards = await repository.getBadgeAwards('user-a');

      expect(awards.length, lessThan(badges.length));
    });
  });

  group('badge showcase', () {
    test('is 6 empty (null) slots until explicitly set', () async {
      final repository = MockAchievementRepository();
      final showcase = await repository.getBadgeShowcase('user-a');
      expect(showcase, hasLength(6));
      expect(showcase.every((id) => id == null), isTrue);
    });

    test('setBadgeShowcase persists each slot at its own fixed position, '
        'per user', () async {
      final repository = MockAchievementRepository();
      await repository.setBadgeShowcase(
        userId: 'user-a',
        badgeIds: ['goal_expert', null, 'matches_100', null, null, null],
      );

      expect(await repository.getBadgeShowcase('user-a'), [
        'goal_expert',
        null,
        'matches_100',
        null,
        null,
        null,
      ]);
      expect(
        (await repository.getBadgeShowcase('user-b')).every((id) => id == null),
        isTrue,
      );
    });

    test(
      'clearing one slot does not shift the positions of the others',
      () async {
        final repository = MockAchievementRepository();
        await repository.setBadgeShowcase(
          userId: 'user-a',
          badgeIds: [
            'player_1_year',
            'goal_expert',
            'matches_100',
            null,
            null,
            null,
          ],
        );

        // Clear slot 0 only.
        await repository.setBadgeShowcase(
          userId: 'user-a',
          badgeIds: [null, 'goal_expert', 'matches_100', null, null, null],
        );

        final showcase = await repository.getBadgeShowcase('user-a');
        expect(showcase[0], isNull);
        expect(showcase[1], 'goal_expert');
        expect(showcase[2], 'matches_100');
      },
    );
  });
}
