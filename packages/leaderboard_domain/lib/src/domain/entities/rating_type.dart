/// Which independent rating track a match result affects. Never combined
/// into a single value — a ranked match affects only [ranked], a
/// tournament match affects only [tournament]. An unranked match affects
/// neither (see `UnrankedNoRatingStrategy`).
enum RatingType { ranked, tournament }

/// Which cost/rating tier a match was played under. The single source of
/// truth both the app layer (energy cost lookup, mode-selector UI) and
/// `MatchSettlementRepository` (strategy selection) key off of — kept
/// here rather than in `apps/game_app` since a pure-Dart domain package
/// cannot import app code. [tournament] is reachable only once the
/// tournament system itself launches (spec: the route/service/model
/// infrastructure must already be ready for it) — the existing
/// Unranked/Ranked mode-selector UI never presents or selects it.
enum MatchMode { unranked, ranked, tournament }
