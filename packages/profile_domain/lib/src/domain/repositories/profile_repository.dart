import 'package:shared_models/shared_models.dart';

import '../entities/profile.dart';

/// The only implementation is [MockProfileRepository] — development-only,
/// seeded with fixed mock statistics (see its doc comment).
abstract interface class ProfileRepository {
  Future<Profile?> getProfile(InternalId userId);

  /// Creates a profile the first time a user is seen (right after
  /// registration/sign-in), or returns the existing one unchanged.
  Future<Profile> ensureProfile({
    required InternalId userId,
    required PlayerId playerId,
    required String username,
    required String displayName,
    required CountryCode countryCode,
    required LocaleTag preferredLocale,
    required DateTime createdAt,
  });

  Future<Profile> updateDisplayName({
    required InternalId userId,
    required String displayName,
  });

  /// Pass `null` to clear the favorite team.
  Future<Profile> updateFavoriteTeam({
    required InternalId userId,
    required String? favoriteTeamId,
  });

  Future<Profile> updatePreferredLocale({
    required InternalId userId,
    required LocaleTag locale,
  });
}
