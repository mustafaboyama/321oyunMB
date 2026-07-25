import 'package:shared_models/shared_models.dart';

import '../entities/avatar_source.dart';
import '../entities/profile.dart';
import '../entities/profile_placeholders.dart';
import '../services/avatar_validation.dart';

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

  /// Throws [InvalidAvatarException] for an [UploadedPhotoAvatarSource]
  /// that fails [validateAvatarSource] — never trust client-side
  /// validation alone. See that function's doc comment for the exact
  /// rules and [maxAvatarBytes]'s doc comment for why this mock stores a
  /// size-capped inline `data:` URL rather than a real uploaded file.
  Future<Profile> updateAvatar({
    required InternalId userId,
    required AvatarSource source,
  });

  /// Increments the aggregate match stats (`totalMatches`, one of
  /// `wins`/`losses`/`draws`, `totalPoints`) after a match settles —
  /// called for every mode, including unranked (spec: "Toplam maç,
  /// kazanma ve kaybetme istatistiklerine eklenebilir"). Ranked/Tournament
  /// Elo are NOT updated here — they live in `leaderboard_domain`'s
  /// `MatchSettlementRepository` instead, kept out of `Profile` for the
  /// same reason tickets/energy are.
  Future<Profile> recordMatchResult({
    required InternalId userId,
    required MatchOutcome outcome,
    required int scoreForUser,
  });
}
