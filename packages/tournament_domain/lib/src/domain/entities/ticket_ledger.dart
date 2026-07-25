import 'package:daily_game_domain/daily_game_domain.dart';
import 'package:equatable/equatable.dart';

/// spec §29: "Create a ledger-style ticket model. Do not model ticket
/// balance as only one editable integer." Every change to a player's
/// ticket count is a [TicketTransaction]; balance is always derived by
/// summing transactions, never written directly.
///
/// [emailVerificationReward] is its own value (not the generic [reward])
/// specifically so a repository can check "does this user already have an
/// [emailVerificationReward] transaction?" as a cheap idempotency guard —
/// see `TournamentRepository.grantEmailVerificationReward`.
enum TicketTransactionType {
  dailyFree,
  purchased,
  reward,
  spent,
  emailVerificationReward,
}

/// Which balance a transaction counts against. [persistent] tickets
/// (purchased, rewards, the email-verification bonus) accumulate forever
/// and must survive the daily reset. [dailyFree] tickets — the grant
/// itself and any spend debited from it — only count toward *today's*
/// Europe/Istanbul balance (see [dailyFreeTicketBalance]); yesterday's
/// `dailyFree` rows are still in the ledger for audit purposes but are
/// worth 0 today. This is what makes "3 free tickets a day, not additive,
/// purchased tickets never expire" true from a plain derived fold —
/// nothing here is a stored/mutable balance field.
enum TicketPool { dailyFree, persistent }

final class TicketTransaction extends Equatable {
  const TicketTransaction({
    required this.id,
    required this.userId,
    required this.amount,
    required this.type,
    required this.pool,
    required this.occurredAt,
  });

  final String id;
  final String userId;

  /// Positive for credits (daily free, purchased, reward), negative for
  /// debits (spent entering a tournament room).
  final int amount;
  final TicketTransactionType type;
  final TicketPool pool;
  final DateTime occurredAt;

  @override
  List<Object?> get props => [id, userId, amount, type, pool, occurredAt];
}

/// A user's ticket balance broken down by [TicketPool] — what the wallet
/// chip and Market ticket section actually display, since "how many
/// tickets total" alone would hide whether the daily reset is about to
/// take any of them away.
final class TicketSummary extends Equatable {
  const TicketSummary({
    required this.dailyFreeTickets,
    required this.persistentTickets,
  });

  final int dailyFreeTickets;
  final int persistentTickets;

  int get totalTickets => dailyFreeTickets + persistentTickets;

  @override
  List<Object?> get props => [dailyFreeTickets, persistentTickets];
}

/// All-time fold over [TicketPool.persistent] rows — this is the part of
/// the balance the daily reset must never touch.
int persistentTicketBalance(List<TicketTransaction> transactions) =>
    transactions
        .where((t) => t.pool == TicketPool.persistent)
        .fold<int>(0, (sum, t) => sum + t.amount);

/// Fold over [TicketPool.dailyFree] rows scoped to [asOf]'s Europe/Istanbul
/// calendar day — a transaction from a previous day is excluded, which is
/// what makes "3 free tickets a day" non-additive without a stored balance
/// field or an explicit "reset" mutation.
int dailyFreeTicketBalance(
  List<TicketTransaction> transactions,
  DateTime asOf,
) {
  final today = istanbulDateOnly(asOf);
  return transactions
      .where(
        (t) =>
            t.pool == TicketPool.dailyFree &&
            istanbulDateOnly(t.occurredAt) == today,
      )
      .fold<int>(0, (sum, t) => sum + t.amount);
}

TicketSummary summarizeTickets(
  List<TicketTransaction> transactions,
  DateTime asOf,
) => TicketSummary(
  dailyFreeTickets: dailyFreeTicketBalance(transactions, asOf),
  persistentTickets: persistentTicketBalance(transactions),
);

/// Default: three free tickets per day (spec §29), plus one bonus ticket
/// for verifying an email address. Both configurable, not hardcoded into
/// the ledger logic or any UI string — see
/// `docs/unresolved-decisions.md`'s "Ticket economy numbers" section,
/// which this reward amount is also an instance of (final numbers are an
/// explicit unresolved product decision, not something to bake in here).
final class TicketEconomyConfig extends Equatable {
  const TicketEconomyConfig({
    this.dailyFreeTickets = 3,
    this.emailVerificationRewardTickets = 1,
  });

  final int dailyFreeTickets;
  final int emailVerificationRewardTickets;

  @override
  List<Object?> get props => [dailyFreeTickets, emailVerificationRewardTickets];
}
