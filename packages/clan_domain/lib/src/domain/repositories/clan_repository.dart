import '../entities/clan_entities.dart';

/// Scaffolded-only contract (spec §22). The only implementation is
/// [MockClanRepository] — in-memory, development-only.
abstract interface class ClanRepository {
  Future<Clan> createClan({
    required String name,
    required String ownerId,
    ClanConfig config = const ClanConfig(),
  });

  Future<Clan?> getClan(String clanId);

  Future<ClanInvitation> inviteMember({
    required String clanId,
    required String invitedUserId,
  });

  Future<ClanJoinRequest> requestToJoin({
    required String clanId,
    required String userId,
  });

  Future<void> respondToJoinRequest({
    required String requestId,
    required bool accept,
  });

  Future<void> removeMember({required String clanId, required String userId});

  Future<List<ClanActivityEntry>> getActivity(String clanId);
}
