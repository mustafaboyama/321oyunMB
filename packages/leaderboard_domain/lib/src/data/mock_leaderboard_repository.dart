import '../domain/entities/leaderboard_entities.dart';
import '../domain/repositories/leaderboard_repository.dart';

/// DEVELOPMENT-ONLY [LeaderboardRepository] returning a fixed set of mock
/// entries regardless of query, purely to exercise the UI. Never
/// authoritative — see `docs/security.md`.
final class MockLeaderboardRepository implements LeaderboardRepository {
  static final List<LeaderboardEntry> _mockEntries = [
    const LeaderboardEntry(
      rank: 1,
      userId: 'user-1',
      displayName: 'Kaan Y.',
      score: 2450,
    ),
    const LeaderboardEntry(
      rank: 2,
      userId: 'user-2',
      displayName: 'Erik J.',
      score: 2310,
    ),
    const LeaderboardEntry(
      rank: 3,
      userId: 'user-3',
      displayName: 'Diego F.',
      score: 2205,
    ),
    const LeaderboardEntry(
      rank: 4,
      userId: 'user-4',
      displayName: 'Marco R.',
      score: 2110,
    ),
    const LeaderboardEntry(
      rank: 5,
      userId: 'user-5',
      displayName: 'James W.',
      score: 2050,
    ),
  ];

  @override
  Future<List<LeaderboardEntry>> getLeaderboard(LeaderboardQuery query) async =>
      List.of(_mockEntries);
}
