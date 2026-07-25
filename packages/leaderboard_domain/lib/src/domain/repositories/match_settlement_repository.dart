import '../entities/match_record.dart';
import '../entities/rating_type.dart';

/// Owns both independent Elo tracks (Ranked, Tournament) and the audit
/// trail of every settled match. The client never computes or submits a
/// resulting rating — every method here takes an *intent* (these two
/// players played this match, here's the score) and returns what the
/// repository computed. The only implementation is
/// `MockMatchSettlementRepository` — development-only; a real backend
/// must independently verify (or itself compute) the score before ever
/// calling this, never trust a client-submitted score as final (spec:
/// "Kullanıcının kendi gönderdiği skor doğrudan doğru kabul edilmemeli").
abstract interface class MatchSettlementRepository {
  /// The user's current rating for [ratingType], derived from their
  /// rating-transaction ledger (baseline 1000 if they have none yet) —
  /// never a stored mutable field.
  Future<int> getCurrentRating({
    required String userId,
    required RatingType ratingType,
  });

  Future<List<MatchRecord>> getMatchRecordsForUser({
    required String userId,
    String? gameId,
  });

  Future<MatchRecord?> getMatchRecord(String matchId);

  /// Settles a completed match. Idempotent: a retried call with the same
  /// [matchId] returns the [MatchRecord] already produced by the first
  /// call instead of applying a rating change a second time (spec:
  /// "Aynı matchId ikinci kez sonuçlandırılamamalı"). [mode] selects the
  /// strategy (`MatchMode.unranked` never touches any rating,
  /// `MatchMode.ranked` affects only Ranked Elo, `MatchMode.tournament`
  /// affects only Tournament Elo). [isDraw] takes priority over the raw
  /// score comparison when true.
  Future<MatchRecord> settleMatch({
    required String matchId,
    required String gameId,
    required MatchMode mode,
    required String playerAId,
    required String playerBId,
    required int scoreA,
    required int scoreB,
    bool isDraw = false,
  });

  /// The non-abandoning player wins outright, at a neutral (no-margin-
  /// bonus) multiplier — there is no real score to measure a margin
  /// from when the match never finished. Idempotent, same as
  /// [settleMatch].
  Future<MatchRecord> abandonMatch({
    required String matchId,
    required String gameId,
    required MatchMode mode,
    required String playerAId,
    required String playerBId,
    required String abandonedByUserId,
  });

  /// No winner, no rating change for either player — but [matchId] is
  /// still consumed (a [MatchRecord] is still written) so a cancelled
  /// match can never later be settled for real. Idempotent, same as
  /// [settleMatch].
  Future<MatchRecord> cancelMatch({
    required String matchId,
    required String gameId,
    required MatchMode mode,
    required String playerAId,
    required String playerBId,
  });
}
