import 'package:equatable/equatable.dart';

/// Lightweight read-model types for `Profile` sections that are typed and
/// real but always empty in this phase (spec §20: badges, match history,
/// ratings, etc. are "Create placeholders... Clearly label unimplemented
/// functionality"). Deliberately minimal and independent of
/// `achievement_domain`/`clan_domain`/`tournament_domain` — those packages
/// own the full entities; `Profile` only needs a summary shape.

final class ProfileBadgeSummary extends Equatable {
  const ProfileBadgeSummary({required this.id, required this.name});

  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

final class ProfileAchievementSummary extends Equatable {
  const ProfileAchievementSummary({
    required this.id,
    required this.name,
    required this.unlockedAt,
  });

  final String id;
  final String name;
  final DateTime unlockedAt;

  @override
  List<Object?> get props => [id, name, unlockedAt];
}

enum ProfileActivityType {
  matchPlayed,
  achievementUnlocked,
  friendAdded,
  clanJoined,
}

final class ProfileActivityEntry extends Equatable {
  const ProfileActivityEntry({
    required this.id,
    required this.type,
    required this.occurredAt,
  });

  final String id;
  final ProfileActivityType type;
  final DateTime occurredAt;

  @override
  List<Object?> get props => [id, type, occurredAt];
}

enum MatchOutcome { win, loss, draw }

final class ProfileMatchHistoryEntry extends Equatable {
  const ProfileMatchHistoryEntry({
    required this.matchId,
    required this.gameId,
    required this.outcome,
    required this.playedAt,
  });

  final String matchId;
  final String gameId;
  final MatchOutcome outcome;
  final DateTime playedAt;

  @override
  List<Object?> get props => [matchId, gameId, outcome, playedAt];
}

final class ProfileRatingEntry extends Equatable {
  const ProfileRatingEntry({
    required this.periodId,
    required this.label,
    required this.rating,
  });

  final String periodId;
  final String label;
  final int rating;

  @override
  List<Object?> get props => [periodId, label, rating];
}

/// A minimal clan-membership view. The full `Clan` entity lives in
/// `clan_domain`; `Profile` only needs enough to render a summary chip.
final class ClanMembershipSummary extends Equatable {
  const ClanMembershipSummary({
    required this.clanId,
    required this.clanName,
    required this.role,
  });

  final String clanId;
  final String clanName;
  final String role;

  @override
  List<Object?> get props => [clanId, clanName, role];
}
