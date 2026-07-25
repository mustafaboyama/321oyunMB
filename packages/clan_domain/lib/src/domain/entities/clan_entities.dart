import 'package:equatable/equatable.dart';

enum ClanRole { owner, admin, member }

final class ClanConfig extends Equatable {
  const ClanConfig({this.maxMembers = 10});

  /// Configurable — spec §22: "The maximum member count must be
  /// configurable." Default matches the spec's example.
  final int maxMembers;

  @override
  List<Object?> get props => [maxMembers];
}

final class ClanMember extends Equatable {
  const ClanMember({
    required this.userId,
    required this.role,
    required this.joinedAt,
  });

  final String userId;
  final ClanRole role;
  final DateTime joinedAt;

  @override
  List<Object?> get props => [userId, role, joinedAt];
}

final class Clan extends Equatable {
  const Clan({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.members,
    required this.config,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String ownerId;
  final List<ClanMember> members;
  final ClanConfig config;
  final DateTime createdAt;

  bool get isFull => members.length >= config.maxMembers;

  @override
  List<Object?> get props => [id, name, ownerId, members, config, createdAt];
}

enum ClanRequestStatus { pending, accepted, declined }

final class ClanInvitation extends Equatable {
  const ClanInvitation({
    required this.id,
    required this.clanId,
    required this.invitedUserId,
    required this.status,
  });

  final String id;
  final String clanId;
  final String invitedUserId;
  final ClanRequestStatus status;

  @override
  List<Object?> get props => [id, clanId, invitedUserId, status];
}

final class ClanJoinRequest extends Equatable {
  const ClanJoinRequest({
    required this.id,
    required this.clanId,
    required this.userId,
    required this.status,
  });

  final String id;
  final String clanId;
  final String userId;
  final ClanRequestStatus status;

  @override
  List<Object?> get props => [id, clanId, userId, status];
}

final class ClanBadge extends Equatable {
  const ClanBadge({
    required this.id,
    required this.clanId,
    required this.awardedAt,
  });

  final String id;
  final String clanId;
  final DateTime awardedAt;

  @override
  List<Object?> get props => [id, clanId, awardedAt];
}

enum ClanActivityType { memberJoined, memberLeft, matchPlayed, badgeAwarded }

final class ClanActivityEntry extends Equatable {
  const ClanActivityEntry({
    required this.clanId,
    required this.type,
    required this.occurredAt,
  });

  final String clanId;
  final ClanActivityType type;
  final DateTime occurredAt;

  @override
  List<Object?> get props => [clanId, type, occurredAt];
}
