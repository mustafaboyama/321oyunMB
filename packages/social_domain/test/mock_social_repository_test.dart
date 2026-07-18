import 'package:social_domain/social_domain.dart';
import 'package:test/test.dart';

void main() {
  test('friend request accept creates a mutual friendship', () async {
    final repository = MockSocialRepository();
    final request = await repository.sendFriendRequest(
      fromUserId: 'a',
      toUserId: 'b',
    );
    expect(request.status, FriendRequestStatus.pending);

    await repository.respondToFriendRequest(
      requestId: request.id,
      accept: true,
    );

    expect(
      (await repository.getFriends('a')).map((f) => f.friendId),
      contains('b'),
    );
    expect(
      (await repository.getFriends('b')).map((f) => f.friendId),
      contains('a'),
    );
  });

  test('declining a friend request does not create a friendship', () async {
    final repository = MockSocialRepository();
    final request = await repository.sendFriendRequest(
      fromUserId: 'a',
      toUserId: 'b',
    );
    await repository.respondToFriendRequest(
      requestId: request.id,
      accept: false,
    );
    expect(await repository.getFriends('a'), isEmpty);
  });

  test('blockUser then unblockUser round-trips', () async {
    final repository = MockSocialRepository();
    await repository.blockUser(userId: 'a', blockedUserId: 'b');
    expect(await repository.getBlockedUsers('a'), hasLength(1));
    await repository.unblockUser(userId: 'a', blockedUserId: 'b');
    expect(await repository.getBlockedUsers('a'), isEmpty);
  });
}
