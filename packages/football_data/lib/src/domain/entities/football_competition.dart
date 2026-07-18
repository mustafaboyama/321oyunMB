import 'package:equatable/equatable.dart';

import 'source_metadata.dart';

final class FootballCompetition extends Equatable {
  const FootballCompetition({
    required this.internalId,
    required this.name,
    required this.source,
    this.countryCode,
  });

  final String internalId;
  final String name;

  /// `null` for international competitions (e.g. Champions League).
  final String? countryCode;
  final SourceMetadata source;

  @override
  List<Object?> get props => [internalId, name, countryCode, source];
}

final class FootballSeason extends Equatable {
  const FootballSeason({
    required this.internalId,
    required this.competitionId,
    required this.label,
    required this.startYear,
    required this.endYear,
    required this.source,
  });

  final String internalId;
  final String competitionId;

  /// e.g. `'2025/26'`.
  final String label;
  final int startYear;
  final int endYear;
  final SourceMetadata source;

  @override
  List<Object?> get props => [
    internalId,
    competitionId,
    label,
    startYear,
    endYear,
    source,
  ];
}
