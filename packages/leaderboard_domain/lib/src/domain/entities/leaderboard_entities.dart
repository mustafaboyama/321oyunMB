import 'package:equatable/equatable.dart';

enum LeaderboardScope {
  general,
  perGame,
  country,
  friends,
  seasonal,
  tournament,
  clan,
}

final class LeaderboardEntry extends Equatable {
  const LeaderboardEntry({
    required this.rank,
    required this.userId,
    required this.displayName,
    required this.score,
  });

  final int rank;
  final String userId;
  final String displayName;
  final int score;

  @override
  List<Object?> get props => [rank, userId, displayName, score];
}

final class LeaderboardQuery extends Equatable {
  const LeaderboardQuery({
    required this.scope,
    this.gameId,
    this.countryCode,
    this.seasonId,
    this.tournamentId,
    this.clanId,
  });

  final LeaderboardScope scope;
  final String? gameId;
  final String? countryCode;
  final String? seasonId;
  final String? tournamentId;
  final String? clanId;

  @override
  List<Object?> get props => [
    scope,
    gameId,
    countryCode,
    seasonId,
    tournamentId,
    clanId,
  ];
}
