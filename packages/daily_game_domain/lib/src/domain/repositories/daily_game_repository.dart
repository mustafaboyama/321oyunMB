import '../entities/daily_game_selection.dart';

/// The single source of truth for "which game is today's Günün Oyunu"
/// (spec §36-38). The only implementation is [MockDailyGameRepository] —
/// see its doc comment. A real backend adapter implements this same
/// interface so every client resolves the identical selection for a
/// given day, never computing it independently — see
/// `docs/daily-game.md`.
abstract interface class DailyGameRepository {
  /// Resolves the Günün Oyunu for [date] (defaults to "today" in
  /// Europe/Istanbul when omitted): a manual override for that day if an
  /// admin has set one, otherwise the deterministic automatic rotation
  /// over [activeGameIdsInOrder].
  ///
  /// [activeGameIdsInOrder] is supplied by the caller each time (already
  /// filtered to active/reachable games and sorted by a stable order)
  /// rather than owned by this repository — this package has no
  /// knowledge of the app's game catalogue, keeping it pure Dart and
  /// decoupled from catalogue content.
  ///
  /// Returns `null` if there is no game to select at all (an empty
  /// [activeGameIdsInOrder] with no manual override either) — never
  /// throws and never fabricates a placeholder id, so a caller can render
  /// a real empty state instead (spec: "Aktif oyun bulunamazsa uygulama
  /// çökmemeli; anlaşılır boş durum/hata mesajı gösterilmeli").
  Future<DailyGameSelection?> getDailyGame({
    required List<String> activeGameIdsInOrder,
    DateTime? date,
  });

  /// Admin-only in practice — callers must gate this behind
  /// `AdminPermission.manageGameConfig` (or equivalent) themselves; this
  /// interface has no concept of "who is calling," matching every other
  /// repository in this workspace (see `docs/security.md`: role-gating in
  /// the UI is a convenience, not a security boundary).
  ///
  /// Setting an override for a [date] that already has one replaces it —
  /// there is exactly one selection per date by construction, so a
  /// second conflicting active manual pick for the same day can never
  /// exist.
  Future<DailyGameSelection> setManualDailyGame({
    required DateTime date,
    required String gameId,
    required String createdBy,
  });

  /// Removes a manual override for [date], if any — the next
  /// [getDailyGame] call for that date falls back to the automatic
  /// rotation.
  Future<void> clearManualDailyGame(DateTime date);

  /// The manual override for [date] specifically, or `null` if that day
  /// is on the automatic rotation — distinct from [getDailyGame], which
  /// always returns *a* resolved selection either way. Used by the admin
  /// screen to show current override state.
  Future<DailyGameSelection?> getManualOverride(DateTime date);
}
