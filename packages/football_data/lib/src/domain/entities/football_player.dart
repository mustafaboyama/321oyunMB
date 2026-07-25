import 'package:equatable/equatable.dart';

import 'source_metadata.dart';

final class FootballPlayer extends Equatable {
  const FootballPlayer({
    required this.internalId,
    required this.fullName,
    required this.nationalityCountryCode,
    required this.position,
    required this.source,
    required this.recognizability,
    this.dateOfBirth,
  });

  final String internalId;
  final String fullName;
  final String nationalityCountryCode;

  /// Free-text placeholder (e.g. `'Forward'`, `'Midfielder'`) — not a
  /// closed enum yet, since a real provider's position taxonomy is
  /// unknown until one is selected.
  final String position;
  final DateTime? dateOfBirth;
  final SourceMetadata source;

  /// How well-known this player is, `1` (obscure) to `5` (iconic) —
  /// required, not derived, since it comes straight from the data
  /// source (Wikidata sitelink/reference count, for the real seed
  /// data). Used to gate which players are eligible answers for
  /// guess-the-player-style games, where an obscure name would make a
  /// question unfairly hard or unanswerable.
  final int recognizability;

  @override
  List<Object?> get props => [
    internalId,
    fullName,
    nationalityCountryCode,
    position,
    dateOfBirth,
    source,
    recognizability,
  ];
}

final class PlayerCareerEntry extends Equatable {
  const PlayerCareerEntry({
    required this.playerId,
    required this.teamId,
    required this.startYear,
    this.endYear,
    this.isLoan = false,
    this.isYouth = false,
    this.isNationalTeam = false,
  });

  final String playerId;
  final String teamId;
  final int startYear;

  /// `null` means the player is still at this team.
  final int? endYear;
  final bool isLoan;
  final bool isYouth;
  final bool isNationalTeam;

  @override
  List<Object?> get props => [
    playerId,
    teamId,
    startYear,
    endYear,
    isLoan,
    isYouth,
    isNationalTeam,
  ];
}

final class PlayerStatistics extends Equatable {
  const PlayerStatistics({
    required this.playerId,
    required this.appearances,
    required this.goals,
    required this.assists,
    this.teamId,
    this.competitionId,
    this.seasonId,
  });

  final String playerId;
  final String? teamId;
  final String? competitionId;
  final String? seasonId;
  final int appearances;
  final int goals;
  final int assists;

  @override
  List<Object?> get props => [
    playerId,
    teamId,
    competitionId,
    seasonId,
    appearances,
    goals,
    assists,
  ];
}
