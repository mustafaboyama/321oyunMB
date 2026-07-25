import '../entities/ticket_ledger.dart';
import '../entities/tournament_entities.dart';

/// Scaffolded-only contract (spec §29). The only implementation is
/// [MockTournamentRepository] — in-memory, development-only, no payments.
abstract interface class TournamentRepository {
  Future<List<Tournament>> getTournaments();

  /// [requestId] makes this idempotent: a retried call with the same id
  /// (e.g. a client timeout that resends the same tap) returns the entry
  /// already recorded for it instead of debiting tickets a second time.
  Future<TournamentEntry> enterTournament({
    required String tournamentId,
    required String userId,
    required String requestId,
  });

  Future<int> getTicketBalance(String userId);

  /// Balance split by [TicketPool] — what the wallet chip and Market
  /// ticket section display, since "how many tickets total" alone hides
  /// whether the daily reset is about to take any of them away.
  Future<TicketSummary> getTicketSummary(String userId, {DateTime? asOf});

  Future<List<TicketTransaction>> getTicketTransactions(String userId);

  /// Grants today's Europe/Istanbul free-ticket allowance — idempotent
  /// per calendar day: a second call the same day is a no-op and returns
  /// `null` rather than crediting a second time (spec: daily grant must
  /// be transactional/idempotent, never additive).
  Future<TicketTransaction?> grantDailyFreeTickets(String userId);

  /// Credits [amount] real-money-purchased tickets, always into
  /// [TicketPool.persistent] (never [TicketPool.dailyFree]) so a
  /// purchase can never be wiped out by the next daily reset. Idempotent
  /// via [requestId] (the store-issued transaction id) — a retried grant
  /// (e.g. a replayed purchase callback) never credits twice.
  Future<TicketTransaction> grantPurchasedTickets({
    required String userId,
    required int amount,
    required String requestId,
  });

  /// Grants the one-time email-verification ticket bonus if — and only
  /// if — this user hasn't already received it. Idempotent by design:
  /// clicking the same verification link twice, the app reopening after
  /// verifying, or a retried/duplicated request must never grant the
  /// reward a second time (spec: "Aynı linke birden fazla basılması ...
  /// ikinci kez ödül vermemeli"). Callers cannot tell from the return
  /// value alone whether verification itself is what changed vs. the
  /// reward specifically — `true` means a new
  /// [TicketTransactionType.emailVerificationReward] transaction was just
  /// recorded; `false` means one already existed and nothing changed.
  Future<bool> grantEmailVerificationReward(String userId);
}
