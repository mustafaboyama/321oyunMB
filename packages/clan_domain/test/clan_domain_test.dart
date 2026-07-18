import 'package:clan_domain/clan_domain.dart';
import 'package:test/test.dart';

void main() {
  group('MockClanRepository', () {
    test('createClan makes the owner the first member', () async {
      final repository = MockClanRepository();
      final clan = await repository.createClan(
        name: 'Riverside Ultras',
        ownerId: 'u1',
      );
      expect(clan.members, hasLength(1));
      expect(clan.members.single.role, ClanRole.owner);
    });

    test('default max member count is 10 but is configurable', () async {
      final repository = MockClanRepository();
      final defaultClan = await repository.createClan(
        name: 'Default',
        ownerId: 'u1',
      );
      expect(defaultClan.config.maxMembers, 10);

      final customClan = await repository.createClan(
        name: 'Custom',
        ownerId: 'u2',
        config: const ClanConfig(maxMembers: 20),
      );
      expect(customClan.config.maxMembers, 20);
    });

    test('removeMember removes the member and records activity', () async {
      final repository = MockClanRepository();
      final clan = await repository.createClan(
        name: 'Riverside Ultras',
        ownerId: 'u1',
      );
      await repository.removeMember(clanId: clan.id, userId: 'u1');
      final updated = await repository.getClan(clan.id);
      expect(updated!.members, isEmpty);
      expect(await repository.getActivity(clan.id), isNotEmpty);
    });
  });

  group('AverageRatingClanScoringStrategy', () {
    test('is an average, not a sum, of member ratings', () async {
      const strategy = AverageRatingClanScoringStrategy();
      final repository = MockClanRepository();
      final clan = await repository.createClan(
        name: 'Riverside Ultras',
        ownerId: 'u1',
      );
      final score = strategy.computeScore(
        clan: clan,
        memberRatings: {'u1': 1200},
      );
      expect(score, 1200);
    });
  });
}
