import 'package:auth_domain/auth_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:leaderboard_domain/leaderboard_domain.dart';

import 'auth_providers.dart';
import 'core_providers.dart';

/// `null` for a guest/unauthenticated session — mirrors
/// `energyStateProvider`'s shape exactly.
final rankedEloProvider = FutureProvider<int?>((ref) async {
  final session = ref.watch(authSessionProvider).value;
  if (session is! AuthenticatedSession) return null;

  final userId = session.user.internalId.value;
  return ref
      .watch(matchSettlementRepositoryProvider)
      .getCurrentRating(userId: userId, ratingType: RatingType.ranked);
});

/// `null` for a guest/unauthenticated session — mirrors
/// `energyStateProvider`'s shape exactly.
final tournamentEloProvider = FutureProvider<int?>((ref) async {
  final session = ref.watch(authSessionProvider).value;
  if (session is! AuthenticatedSession) return null;

  final userId = session.user.internalId.value;
  return ref
      .watch(matchSettlementRepositoryProvider)
      .getCurrentRating(userId: userId, ratingType: RatingType.tournament);
});

/// The user's personal-best score per `gameId`, across every settled
/// match (ranked, unranked, and — once playable — tournament) — backs
/// the games grid's "record" chip. Reuses the same match-record ledger
/// built for Elo settlement rather than a third storage mechanism.
/// Empty for a guest session.
final gameBestScoresProvider = FutureProvider<Map<String, int>>((ref) async {
  final session = ref.watch(authSessionProvider).value;
  if (session is! AuthenticatedSession) return const {};

  final userId = session.user.internalId.value;
  final records = await ref
      .watch(matchSettlementRepositoryProvider)
      .getMatchRecordsForUser(userId: userId);

  final best = <String, int>{};
  for (final record in records) {
    final score = record.playerAId == userId ? record.scoreA : record.scoreB;
    final current = best[record.gameId];
    if (current == null || score > current) best[record.gameId] = score;
  }
  return best;
});
