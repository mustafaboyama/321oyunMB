import 'dart:typed_data';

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

  group('recordMatchResult', () {
    test('increments totalMatches, wins, and totalPoints on a win', () async {
      final repository = MockProfileRepository();
      final before = await seed(repository);

      final after = await repository.recordMatchResult(
        userId: userId,
        outcome: MatchOutcome.win,
        scoreForUser: 120,
      );

      expect(after.totalMatches, before.totalMatches + 1);
      expect(after.wins, before.wins + 1);
      expect(after.losses, before.losses);
      expect(after.draws, before.draws);
      expect(after.totalPoints, before.totalPoints + 120);
    });

    test('increments losses on a loss, draws on a draw', () async {
      final repository = MockProfileRepository();
      final before = await seed(repository);

      final afterLoss = await repository.recordMatchResult(
        userId: userId,
        outcome: MatchOutcome.loss,
        scoreForUser: 10,
      );
      final afterDraw = await repository.recordMatchResult(
        userId: userId,
        outcome: MatchOutcome.draw,
        scoreForUser: 50,
      );

      expect(afterLoss.losses, before.losses + 1);
      expect(afterDraw.draws, before.draws + 1);
    });

    test('lossRate does not error at zero matches, and matches winRate\'s '
        'shape once matches exist', () async {
      final repository = MockProfileRepository();
      final profile = await seed(repository);
      expect(
        profile.lossRate,
        closeTo(profile.losses / profile.totalMatches, 0.0001),
      );

      final freshProfile = profile.copyWith(
        totalMatches: 0,
        wins: 0,
        losses: 0,
        draws: 0,
      );
      expect(freshProfile.lossRate, 0);
      expect(freshProfile.winRate, 0);
    });
  });

  group('updateAvatar', () {
    test('a preset avatar is stored as preset:<id>', () async {
      final repository = MockProfileRepository();
      await seed(repository);

      final updated = await repository.updateAvatar(
        userId: userId,
        source: const PresetAvatarSource(presetId: 'ball_green'),
      );

      expect(updated.avatarUrl, 'preset:ball_green');
    });

    test('a valid uploaded photo is stored as a data: URL', () async {
      final repository = MockProfileRepository();
      await seed(repository);

      final updated = await repository.updateAvatar(
        userId: userId,
        source: UploadedPhotoAvatarSource(
          bytes: Uint8List.fromList([1, 2, 3, 4]),
          mimeType: 'image/png',
        ),
      );

      expect(updated.avatarUrl, startsWith('data:image/png;base64,'));
    });

    test('rejects an unsupported file type', () async {
      final repository = MockProfileRepository();
      await seed(repository);

      expect(
        () => repository.updateAvatar(
          userId: userId,
          source: UploadedPhotoAvatarSource(
            bytes: Uint8List.fromList([1, 2, 3]),
            mimeType: 'image/gif',
          ),
        ),
        throwsA(isA<InvalidAvatarException>()),
      );
    });

    test('rejects a file over the size limit', () async {
      final repository = MockProfileRepository();
      await seed(repository);

      expect(
        () => repository.updateAvatar(
          userId: userId,
          source: UploadedPhotoAvatarSource(
            bytes: Uint8List(maxAvatarBytes + 1),
            mimeType: 'image/jpeg',
          ),
        ),
        throwsA(isA<InvalidAvatarException>()),
      );
    });

    test('a rejected upload does not change the existing avatar', () async {
      final repository = MockProfileRepository();
      await seed(repository);
      await repository.updateAvatar(
        userId: userId,
        source: const PresetAvatarSource(presetId: 'trophy_gold'),
      );

      await expectLater(
        repository.updateAvatar(
          userId: userId,
          source: UploadedPhotoAvatarSource(
            bytes: Uint8List(maxAvatarBytes + 1),
            mimeType: 'image/jpeg',
          ),
        ),
        throwsA(isA<InvalidAvatarException>()),
      );

      final profile = await repository.getProfile(userId);
      expect(profile!.avatarUrl, 'preset:trophy_gold');
    });
  });
}
