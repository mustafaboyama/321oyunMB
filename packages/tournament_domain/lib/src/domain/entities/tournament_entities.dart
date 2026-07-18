import 'package:equatable/equatable.dart';

final class Tournament extends Equatable {
  const Tournament({
    required this.id,
    required this.name,
    required this.entryTicketCost,
    required this.rounds,
  });

  final String id;
  final String name;
  final int entryTicketCost;
  final List<TournamentRound> rounds;

  @override
  List<Object?> get props => [id, name, entryTicketCost, rounds];
}

final class TournamentRound extends Equatable {
  const TournamentRound({required this.roundNumber, required this.gameId});

  final int roundNumber;
  final String gameId;

  @override
  List<Object?> get props => [roundNumber, gameId];
}

final class TournamentEntry extends Equatable {
  const TournamentEntry({
    required this.tournamentId,
    required this.userId,
    required this.enteredAt,
  });

  final String tournamentId;
  final String userId;
  final DateTime enteredAt;

  @override
  List<Object?> get props => [tournamentId, userId, enteredAt];
}

final class TournamentReward extends Equatable {
  const TournamentReward({
    required this.tournamentId,
    required this.placement,
    required this.ticketReward,
  });

  final String tournamentId;
  final int placement;
  final int ticketReward;

  @override
  List<Object?> get props => [tournamentId, placement, ticketReward];
}
