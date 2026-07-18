import 'package:profile_domain/profile_domain.dart';
import 'package:shared_models/shared_models.dart';
import 'package:test/test.dart';

void main() {
  final userId = InternalId('user-1');
  final playerId = PlayerId('5831047296');

  Future<Profile> seed(MockProfileRepository repository) =>
      repository.ensureProfile(
        userId: userId,
        playerId: playerId,
        username: 'mustafaboyama',
        displayName: 'Mustafa Boyama',
        countryCode: CountryCode('TR'),
        preferredLocale: LocaleTag('tr'),
        createdAt: DateTime(2026, 1, 1),
      );

  group('ensureProfile', () {
    test('creates a profile with deterministic mock stats', () async {
      final repository = MockProfileRepository();
      final profile = await seed(repository);

      expect(profile.totalMatches, greaterThan(0));
      expect(
        profile.wins + profile.losses + profile.draws,
        profile.totalMatches,
      );
      expect(
        profile.winRate,
        closeTo(profile.wins / profile.totalMatches, 0.0001),
      );
    });

    test('is idempotent — calling twice does not reset stats', () async {
      final repository = MockProfileRepository();
      final first = await seed(repository);
      final second = await seed(repository);
      expect(first, second);
    });

    test('internal id is never derived from the public player id', () async {
      final repository = MockProfileRepository();
      final profile = await seed(repository);
      expect(profile.userId.value, isNot(contains(profile.playerId.value)));
    });
  });

  group('updateDisplayName', () {
    test('changes only the display name', () async {
      final repository = MockProfileRepository();
      await seed(repository);
      final updated = await repository.updateDisplayName(
        userId: userId,
        displayName: 'New Name',
      );
      expect(updated.displayName, 'New Name');
      expect(updated.username, 'mustafaboyama');
    });
  });

  group('updateFavoriteTeam', () {
    test('sets and clears the favorite team', () async {
      final repository = MockProfileRepository();
      await seed(repository);

      final withTeam = await repository.updateFavoriteTeam(
        userId: userId,
        favoriteTeamId: 'team-42',
      );
      expect(withTeam.favoriteTeamId, 'team-42');

      final cleared = await repository.updateFavoriteTeam(
        userId: userId,
        favoriteTeamId: null,
      );
      expect(cleared.favoriteTeamId, isNull);
    });
  });

  group('updatePreferredLocale', () {
    test('updates the profile locale', () async {
      final repository = MockProfileRepository();
      await seed(repository);
      final updated = await repository.updatePreferredLocale(
        userId: userId,
        locale: LocaleTag('en'),
      );
      expect(updated.preferredLocale.value, 'en');
    });
  });

  group('getProfile', () {
    test('returns null before ensureProfile has been called', () async {
      final repository = MockProfileRepository();
      expect(await repository.getProfile(userId), isNull);
    });
  });
}
