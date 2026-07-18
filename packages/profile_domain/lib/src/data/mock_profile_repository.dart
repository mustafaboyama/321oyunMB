import 'package:shared_models/shared_models.dart';

import '../domain/entities/profile.dart';
import '../domain/repositories/profile_repository.dart';

/// DEVELOPMENT-ONLY in-memory [ProfileRepository]. Statistics are fixed,
/// deterministic mock numbers seeded once per user (not random), never
/// from a real match history — see `docs/profile.md`.
final class MockProfileRepository implements ProfileRepository {
  final Map<String, Profile> _profilesByUserId = {};

  @override
  Future<Profile?> getProfile(InternalId userId) async =>
      _profilesByUserId[userId.value];

  @override
  Future<Profile> ensureProfile({
    required InternalId userId,
    required PlayerId playerId,
    required String username,
    required String displayName,
    required CountryCode countryCode,
    required LocaleTag preferredLocale,
    required DateTime createdAt,
  }) async {
    final existing = _profilesByUserId[userId.value];
    if (existing != null) return existing;

    final profile = Profile(
      userId: userId,
      playerId: playerId,
      username: username,
      displayName: displayName,
      countryCode: countryCode,
      preferredLocale: preferredLocale,
      createdAt: createdAt,
      totalPlayTimeSeconds: 18_400,
      totalMatches: 42,
      totalChallenges: 12,
      wins: 21,
      losses: 15,
      draws: 6,
      generalRating: 1187,
      perGameRatings: const {
        'transfer_detective': 1204,
        'one_club_players': 1150,
        'career_breakpoint': 1206,
      },
      friendsCount: 3,
    );
    _profilesByUserId[userId.value] = profile;
    return profile;
  }

  @override
  Future<Profile> updateDisplayName({
    required InternalId userId,
    required String displayName,
  }) async {
    final profile = _requireProfile(userId);
    final updated = profile.copyWith(displayName: displayName);
    _profilesByUserId[userId.value] = updated;
    return updated;
  }

  @override
  Future<Profile> updateFavoriteTeam({
    required InternalId userId,
    required String? favoriteTeamId,
  }) async {
    final profile = _requireProfile(userId);
    final updated = favoriteTeamId == null
        ? profile.copyWith(clearFavoriteTeam: true)
        : profile.copyWith(favoriteTeamId: favoriteTeamId);
    _profilesByUserId[userId.value] = updated;
    return updated;
  }

  @override
  Future<Profile> updatePreferredLocale({
    required InternalId userId,
    required LocaleTag locale,
  }) async {
    final profile = _requireProfile(userId);
    final updated = profile.copyWith(preferredLocale: locale);
    _profilesByUserId[userId.value] = updated;
    return updated;
  }

  Profile _requireProfile(InternalId userId) {
    final profile = _profilesByUserId[userId.value];
    if (profile == null) {
      throw StateError(
        'No profile exists for user ${userId.value}; call ensureProfile first',
      );
    }
    return profile;
  }
}
