import 'dart:convert';

import 'package:shared_models/shared_models.dart';

import '../domain/entities/avatar_source.dart';
import '../domain/entities/profile.dart';
import '../domain/entities/profile_placeholders.dart';
import '../domain/repositories/profile_repository.dart';
import '../domain/services/avatar_validation.dart';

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

  @override
  Future<Profile> updateAvatar({
    required InternalId userId,
    required AvatarSource source,
  }) async {
    final validationError = validateAvatarSource(source);
    if (validationError != null) {
      throw InvalidAvatarException(validationError);
    }

    final profile = _requireProfile(userId);
    // Stored as a size-capped inline `data:` URL, not a real uploaded
    // file at a generated object key (`safeAvatarFilename`) — see
    // `maxAvatarBytes`'s doc comment for why.
    final avatarUrl = switch (source) {
      UploadedPhotoAvatarSource(:final bytes, :final mimeType) =>
        'data:$mimeType;base64,${base64Encode(bytes)}',
      PresetAvatarSource(:final presetId) => 'preset:$presetId',
    };

    final updated = profile.copyWith(avatarUrl: avatarUrl);
    _profilesByUserId[userId.value] = updated;
    return updated;
  }

  @override
  Future<Profile> recordMatchResult({
    required InternalId userId,
    required MatchOutcome outcome,
    required int scoreForUser,
  }) async {
    final profile = _requireProfile(userId);
    final updated = profile.copyWith(
      totalMatches: profile.totalMatches + 1,
      wins: profile.wins + (outcome == MatchOutcome.win ? 1 : 0),
      losses: profile.losses + (outcome == MatchOutcome.loss ? 1 : 0),
      draws: profile.draws + (outcome == MatchOutcome.draw ? 1 : 0),
      totalPoints: profile.totalPoints + scoreForUser,
    );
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
