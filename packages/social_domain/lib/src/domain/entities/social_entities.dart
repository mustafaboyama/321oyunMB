import 'package:equatable/equatable.dart';

/// Scaffolded-only models for the planned social system (spec §21). No
/// backend exists; see `packages/social_domain/README.md`.

enum FriendRequestStatus { pending, accepted, declined }

final class FriendRequest extends Equatable {
  const FriendRequest({
    required this.id,
    required this.fromUserId,
    required this.toUserId,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String fromUserId;
  final String toUserId;
  final FriendRequestStatus status;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, fromUserId, toUserId, status, createdAt];
}

final class Friendship extends Equatable {
  const Friendship({
    required this.userId,
    required this.friendId,
    required this.since,
  });

  final String userId;
  final String friendId;
  final DateTime since;

  @override
  List<Object?> get props => [userId, friendId, since];
}

final class BlockedUser extends Equatable {
  const BlockedUser({
    required this.userId,
    required this.blockedUserId,
    required this.blockedAt,
  });

  final String userId;
  final String blockedUserId;
  final DateTime blockedAt;

  @override
  List<Object?> get props => [userId, blockedUserId, blockedAt];
}

final class InviteLink extends Equatable {
  const InviteLink({
    required this.code,
    required this.createdByUserId,
    required this.expiresAt,
  });

  final String code;
  final String createdByUserId;
  final DateTime? expiresAt;

  @override
  List<Object?> get props => [code, createdByUserId, expiresAt];
}

enum GameInvitationStatus { pending, accepted, declined, expired }

final class DirectGameInvitation extends Equatable {
  const DirectGameInvitation({
    required this.id,
    required this.fromUserId,
    required this.toUserId,
    required this.gameId,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String fromUserId;
  final String toUserId;
  final String gameId;
  final GameInvitationStatus status;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    id,
    fromUserId,
    toUserId,
    gameId,
    status,
    createdAt,
  ];
}

final class RecentOpponent extends Equatable {
  const RecentOpponent({
    required this.userId,
    required this.opponentUserId,
    required this.lastPlayedAt,
  });

  final String userId;
  final String opponentUserId;
  final DateTime lastPlayedAt;

  @override
  List<Object?> get props => [userId, opponentUserId, lastPlayedAt];
}
