import 'package:equatable/equatable.dart';

import 'rating_type.dart';

/// One entry in a user's rating history for one [RatingType] — the
/// "rating transaction history" match results must be stored in,
/// mirroring `tournament_domain`'s `TicketTransaction` ledger shape
/// exactly: a rating is always derived by folding these, never stored as
/// a single mutable field.
final class RatingTransaction extends Equatable {
  const RatingTransaction({
    required this.transactionId,
    required this.userId,
    required this.ratingType,
    required this.matchId,
    required this.delta,
    required this.ratingBefore,
    required this.ratingAfter,
    required this.occurredAt,
  });

  final String transactionId;
  final String userId;
  final RatingType ratingType;
  final String matchId;

  /// Positive for a gain, negative for a loss. `ratingAfter - ratingBefore`
  /// always equals this exactly.
  final int delta;
  final int ratingBefore;
  final int ratingAfter;
  final DateTime occurredAt;

  @override
  List<Object?> get props => [
    transactionId,
    userId,
    ratingType,
    matchId,
    delta,
    ratingBefore,
    ratingAfter,
    occurredAt,
  ];
}
