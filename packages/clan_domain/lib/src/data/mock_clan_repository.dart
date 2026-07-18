import '../domain/entities/clan_entities.dart';
import '../domain/repositories/clan_repository.dart';

/// DEVELOPMENT-ONLY in-memory [ClanRepository].
final class MockClanRepository implements ClanRepository {
  final Map<String, Clan> _clansById = {};
  final Map<String, List<ClanActivityEntry>> _activityByClanId = {};
  int _idCounter = 0;

  @override
  Future<Clan> createClan({
    required String name,
    required String ownerId,
    ClanConfig config = const ClanConfig(),
  }) async {
    final clan = Clan(
      id: 'clan-${_idCounter++}',
      name: name,
      ownerId: ownerId,
      members: [
        ClanMember(
          userId: ownerId,
          role: ClanRole.owner,
          joinedAt: DateTime.now(),
        ),
      ],
      config: config,
      createdAt: DateTime.now(),
    );
    _clansById[clan.id] = clan;
    return clan;
  }

  @override
  Future<Clan?> getClan(String clanId) async => _clansById[clanId];

  @override
  Future<ClanInvitation> inviteMember({
    required String clanId,
    required String invitedUserId,
  }) async => ClanInvitation(
    id: 'invite-${_idCounter++}',
    clanId: clanId,
    invitedUserId: invitedUserId,
    status: ClanRequestStatus.pending,
  );

  @override
  Future<ClanJoinRequest> requestToJoin({
    required String clanId,
    required String userId,
  }) async => ClanJoinRequest(
    id: 'joinreq-${_idCounter++}',
    clanId: clanId,
    userId: userId,
    status: ClanRequestStatus.pending,
  );

  @override
  Future<void> respondToJoinRequest({
    required String requestId,
    required bool accept,
  }) async {
    // Mock does not track pending requests by id beyond creation; a real
    // backend adapter would persist and mutate them.
  }

  @override
  Future<void> removeMember({
    required String clanId,
    required String userId,
  }) async {
    final clan = _clansById[clanId];
    if (clan == null) return;
    _clansById[clanId] = Clan(
      id: clan.id,
      name: clan.name,
      ownerId: clan.ownerId,
      members: clan.members.where((m) => m.userId != userId).toList(),
      config: clan.config,
      createdAt: clan.createdAt,
    );
    _activityByClanId
        .putIfAbsent(clanId, () => [])
        .add(
          ClanActivityEntry(
            clanId: clanId,
            type: ClanActivityType.memberLeft,
            occurredAt: DateTime.now(),
          ),
        );
  }

  @override
  Future<List<ClanActivityEntry>> getActivity(String clanId) async =>
      _activityByClanId[clanId] ?? const [];
}
