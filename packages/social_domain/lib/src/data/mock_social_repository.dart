import 'package:shared_models/shared_models.dart';

import '../domain/entities/social_entities.dart';
import '../domain/repositories/social_repository.dart';

/// DEVELOPMENT-ONLY in-memory [SocialRepository]. Nothing here is
/// persisted beyond the process lifetime and there is no server-side
/// validation. See `packages/social_domain/README.md`.
final class MockSocialRepository implements SocialRepository {
  final List<FriendRequest> _requests = [];
  final List<Friendship> _friendships = [];
  final List<BlockedUser> _blocked = [];
  final List<RecentOpponent> _recentOpponents = [];
  int _idCounter = 0;

  @override
  Future<FriendRequest> sendFriendRequest({
    required String fromUserId,
    required String toUserId,
  }) async {
    final request = FriendRequest(
      id: 'freq-${_idCounter++}',
      fromUserId: fromUserId,
      toUserId: toUserId,
      status: FriendRequestStatus.pending,
      createdAt: DateTime.now(),
    );
    _requests.add(request);
    return request;
  }

  @override
  Future<void> respondToFriendRequest({
    required String requestId,
    required bool accept,
  }) async {
    final index = _requests.indexWhere((r) => r.id == requestId);
    if (index == -1) return;
    final request = _requests[index];
    _requests[index] = FriendRequest(
      id: request.id,
      fromUserId: request.fromUserId,
      toUserId: request.toUserId,
      status: accept
          ? FriendRequestStatus.accepted
          : FriendRequestStatus.declined,
      createdAt: request.createdAt,
    );
    if (accept) {
      final now = DateTime.now();
      _friendships.add(
        Friendship(
          userId: request.fromUserId,
          friendId: request.toUserId,
          since: now,
        ),
      );
      _friendships.add(
        Friendship(
          userId: request.toUserId,
          friendId: request.fromUserId,
          since: now,
        ),
      );
    }
  }

  @override
  Future<List<Friendship>> getFriends(String userId) async =>
      _friendships.where((f) => f.userId == userId).toList();

  @override
  Future<Paginated<String>> searchUsersByUsername(String query) async =>
      const Paginated.empty();

  @override
  Future<String?> searchUserByPlayerId(PlayerId playerId) async => null;

  @override
  Future<InviteLink> createInviteLink(String userId) async => InviteLink(
    code: 'invite-${_idCounter++}',
    createdByUserId: userId,
    expiresAt: DateTime.now().add(const Duration(days: 7)),
  );

  @override
  Future<DirectGameInvitation> sendGameInvitation({
    required String fromUserId,
    required String toUserId,
    required String gameId,
  }) async => DirectGameInvitation(
    id: 'invite-${_idCounter++}',
    fromUserId: fromUserId,
    toUserId: toUserId,
    gameId: gameId,
    status: GameInvitationStatus.pending,
    createdAt: DateTime.now(),
  );

  @override
  Future<void> blockUser({
    required String userId,
    required String blockedUserId,
  }) async {
    _blocked.add(
      BlockedUser(
        userId: userId,
        blockedUserId: blockedUserId,
        blockedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<void> unblockUser({
    required String userId,
    required String blockedUserId,
  }) async {
    _blocked.removeWhere(
      (b) => b.userId == userId && b.blockedUserId == blockedUserId,
    );
  }

  @override
  Future<List<BlockedUser>> getBlockedUsers(String userId) async =>
      _blocked.where((b) => b.userId == userId).toList();

  @override
  Future<List<RecentOpponent>> getRecentOpponents(String userId) async =>
      _recentOpponents.where((o) => o.userId == userId).toList();
}
