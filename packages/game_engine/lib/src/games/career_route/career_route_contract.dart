import 'package:equatable/equatable.dart';

/// Scaffolded only — no path-finding/validation engine exists yet (spec
/// §26: "The future engine should support..."). This models the rule
/// configuration a future implementation must honor.
final class CareerRouteRules extends Equatable {
  const CareerRouteRules({
    this.minPathLength = 2,
    this.maxPathLength = 6,
    this.allowMultipleValidPaths = true,
    this.timeLimit = const Duration(seconds: 60),
    this.includeYouthTeams = false,
    this.includeLoans = true,
    this.includeNationalTeam = false,
  });

  final int minPathLength;
  final int maxPathLength;
  final bool allowMultipleValidPaths;
  final Duration timeLimit;
  final bool includeYouthTeams;
  final bool includeLoans;
  final bool includeNationalTeam;

  @override
  List<Object?> get props => [
    minPathLength,
    maxPathLength,
    allowMultipleValidPaths,
    timeLimit,
    includeYouthTeams,
    includeLoans,
    includeNationalTeam,
  ];
}

final class CareerRoutePrompt extends Equatable {
  const CareerRoutePrompt({
    required this.startPlayerId,
    required this.endPlayerId,
    required this.rules,
  });

  final String startPlayerId;
  final String endPlayerId;
  final CareerRouteRules rules;

  @override
  List<Object?> get props => [startPlayerId, endPlayerId, rules];
}
