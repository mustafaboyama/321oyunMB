import 'package:equatable/equatable.dart';

final class PlayerQuery extends Equatable {
  const PlayerQuery({
    this.nameContains,
    this.teamId,
    this.nationalityCountryCode,
  });

  final String? nameContains;
  final String? teamId;
  final String? nationalityCountryCode;

  @override
  List<Object?> get props => [nameContains, teamId, nationalityCountryCode];
}

final class TeamQuery extends Equatable {
  const TeamQuery({this.nameContains, this.countryCode});

  final String? nameContains;
  final String? countryCode;

  @override
  List<Object?> get props => [nameContains, countryCode];
}

final class PlayerStatisticsQuery extends Equatable {
  const PlayerStatisticsQuery({
    required this.playerId,
    this.competitionId,
    this.seasonId,
  });

  final String playerId;
  final String? competitionId;
  final String? seasonId;

  @override
  List<Object?> get props => [playerId, competitionId, seasonId];
}
