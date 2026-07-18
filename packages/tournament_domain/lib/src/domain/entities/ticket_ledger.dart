import 'package:equatable/equatable.dart';

/// spec §29: "Create a ledger-style ticket model. Do not model ticket
/// balance as only one editable integer." Every change to a player's
/// ticket count is a [TicketTransaction]; balance is always derived by
/// summing transactions, never written directly.
enum TicketTransactionType { dailyFree, purchased, reward, spent }

final class TicketTransaction extends Equatable {
  const TicketTransaction({
    required this.id,
    required this.userId,
    required this.amount,
    required this.type,
    required this.occurredAt,
  });

  final String id;
  final String userId;

  /// Positive for credits (daily free, purchased, reward), negative for
  /// debits (spent entering a tournament room).
  final int amount;
  final TicketTransactionType type;
  final DateTime occurredAt;

  @override
  List<Object?> get props => [id, userId, amount, type, occurredAt];
}

/// Default: three free tickets per day (spec §29). Configurable, not
/// hardcoded into the ledger logic itself.
final class TicketEconomyConfig extends Equatable {
  const TicketEconomyConfig({this.dailyFreeTickets = 3});

  final int dailyFreeTickets;

  @override
  List<Object?> get props => [dailyFreeTickets];
}
