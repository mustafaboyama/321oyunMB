import 'package:football_data/football_data.dart';

/// `true` if [source] came from the real, Wikidata-sourced import (see
/// `docs/football-data.md`) rather than the small hand-authored fictional
/// pool (`Riverside United`, `Kaan Yıldız`, ...). Games built entirely
/// around real football trivia (Team Intersection, Guess the Player) use
/// this to exclude the fictional pool — mixing an obviously-fake club or
/// player name in among otherwise-real ones would read as a bug, not a
/// design choice. `career_breakpoint` deliberately does the opposite
/// (only the fictional pool has [PlayerStatistics]), so this filter is
/// opt-in per generator, not applied globally in `MockFootballDataProvider`.
bool isFromRealDataSource(SourceMetadata source) => source.externalMappings.any(
  (mapping) => mapping.providerName == 'wikidata',
);
