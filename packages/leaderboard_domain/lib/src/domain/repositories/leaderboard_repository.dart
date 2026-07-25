import '../entities/leaderboard_entities.dart';

/// Scaffolded-only contract (spec §24). The only implementation is
/// [MockLeaderboardRepository] — fixed in-memory entries, no backend, and
/// explicitly not server-authoritative (see `docs/security.md`).
abstract interface class LeaderboardRepository {
  Future<List<LeaderboardEntry>> getLeaderboard(LeaderboardQuery query);
}
