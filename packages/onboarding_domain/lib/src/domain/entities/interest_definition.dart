import 'package:equatable/equatable.dart';

/// A selectable interest topic (spec §16), identified by a stable [id].
/// Display names are a localization concern and are looked up by the app
/// from [id], not stored here — this keeps the catalogue backend-friendly
/// (a future repository could fetch it remotely without changing the
/// shape callers depend on).
final class InterestDefinition extends Equatable {
  const InterestDefinition({required this.id});

  final String id;

  @override
  List<Object?> get props => [id];
}

/// Default interest catalogue. Deliberately a plain data list rather than
/// a Dart `enum`, so it can be replaced by a repository-fetched list later
/// without an API-breaking change (spec §16: "Keep interests as
/// configurable data, not a hardcoded enum where avoidable").
final class InterestCatalog {
  const InterestCatalog._();

  static const List<InterestDefinition> defaults = [
    InterestDefinition(id: 'super_lig'),
    InterestDefinition(id: 'premier_league'),
    InterestDefinition(id: 'la_liga'),
    InterestDefinition(id: 'serie_a'),
    InterestDefinition(id: 'bundesliga'),
    InterestDefinition(id: 'ligue_1'),
    InterestDefinition(id: 'champions_league'),
    InterestDefinition(id: 'europa_league'),
    InterestDefinition(id: 'national_teams'),
    InterestDefinition(id: 'transfers'),
    InterestDefinition(id: 'football_legends'),
    InterestDefinition(id: 'player_careers'),
    InterestDefinition(id: 'formations'),
    InterestDefinition(id: 'football_statistics'),
  ];
}
