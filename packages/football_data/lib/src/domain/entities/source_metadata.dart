import 'package:equatable/equatable.dart';

/// How confident this repository is that a record is correct. All mock
/// seed data is `unverified` — there is no editorial review process yet.
enum VerificationStatus { unverified, reviewed, verified }

/// A single external provider's identifier for an internal entity.
/// Multiple mappings can coexist (e.g. the same team known to two
/// different data providers under different IDs) once a real provider is
/// integrated — see `docs/football-data.md`.
final class ExternalSourceMapping extends Equatable {
  const ExternalSourceMapping({
    required this.providerName,
    required this.externalId,
  });

  final String providerName;
  final String externalId;

  @override
  List<Object?> get props => [providerName, externalId];
}

/// Provenance metadata attached to every football entity, so a future
/// real data-import pipeline has somewhere to record confidence/version
/// information without a schema change.
final class SourceMetadata extends Equatable {
  const SourceMetadata({
    required this.lastUpdated,
    required this.dataVersion,
    this.verificationStatus = VerificationStatus.unverified,
    this.confidenceNote,
    this.externalMappings = const [],
  });

  final DateTime lastUpdated;
  final String dataVersion;
  final VerificationStatus verificationStatus;
  final String? confidenceNote;
  final List<ExternalSourceMapping> externalMappings;

  @override
  List<Object?> get props => [
    lastUpdated,
    dataVersion,
    verificationStatus,
    confidenceNote,
    externalMappings,
  ];
}
