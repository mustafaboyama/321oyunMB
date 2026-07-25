import 'package:equatable/equatable.dart';

import 'source_metadata.dart';

final class FootballTeam extends Equatable {
  const FootballTeam({
    required this.internalId,
    required this.name,
    required this.shortName,
    required this.countryCode,
    required this.source,
  });

  final String internalId;
  final String name;
  final String shortName;
  final String countryCode;
  final SourceMetadata source;

  @override
  List<Object?> get props => [internalId, name, shortName, countryCode, source];
}
