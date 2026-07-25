import 'package:shared_models/shared_models.dart';

import '../entities/social_entities.dart';

/// Scaffolded-only contract for the planned friends/social system (spec
/// §21). The only implementation is [MockSocialRepository] — in-memory,
/// development-only, no backend.
abstract interface class SocialRepository {
  Future<FriendRequest> sendFriendRequest({
    required String fromUserId,
    required String toUserId,
  });

  Future<void> respondToFriendRequest({
    required String requestId,
    required bool accept,
  });

  Future<List<Friendship>> getFriends(String userId);

  Future<Paginated<String>> searchUsersByUsername(String query);

  Future<String?> searchUserByPlayerId(PlayerId playerId);

  Future<InviteLink> createInviteLink(String userId);

  Future<DirectGameInvitation> sendGameInvitation({
    required String fromUserId,
    required String toUserId,
    required String gameId,
  });

  Future<void> blockUser({
    required String userId,
    required String blockedUserId,
  });

  Future<void> unblockUser({
    required String userId,
    required String blockedUserId,
  });

  Future<List<BlockedUser>> getBlockedUsers(String userId);

  Future<List<RecentOpponent>> getRecentOpponents(String userId);
}
