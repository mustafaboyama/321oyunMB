/// Barrel for every embedded seed-data source. See `seed/fictional_seed_data.dart`
/// for why this is an embedded Dart string rather than a runtime-loaded JSON
/// asset (a pure-Dart package has no reliable cross-platform filesystem/asset
/// access), and `docs/football-data.md` for the fictional-vs-real split.
library;

export 'seed/fictional_seed_data.dart';
export 'seed/real_careers_seed_data.dart';
export 'seed/real_players_seed_data.dart';
export 'seed/real_teams_seed_data.dart';
