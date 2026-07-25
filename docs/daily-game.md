# Günün Oyunu (Daily Game)

## Overview

Home (`apps/game_app`) features one game per Europe/Istanbul calendar day — a Günün Oyunu card
and a "Hemen Oyna" (Play Now) button directly beneath it. Both read the same resolved selection,
so they can never disagree about which game is featured today. The selection is either the
deterministic automatic rotation, or an admin's manual override for that date, which always takes
priority when present.

The domain logic (rotation formula, timezone normalization, override storage) lives in the
pure-Dart package `packages/daily_game_domain`, mirroring every other `*_domain` package's
`domain/` + `data/`-only shape (see `docs/architecture.md` §2).

## Data model

`DailyGameSelection` (`packages/daily_game_domain/lib/src/domain/entities/daily_game_selection.dart`)
is the one type both the card and the button consume:

| Field | Type | Notes |
|---|---|---|
| `date` | `DateTime` | Europe/Istanbul calendar day, always `istanbulDateOnly`-normalized |
| `gameId` | `String` | Matches a `GameCatalogEntry.id` in `apps/game_app`'s game catalogue |
| `timezone` | `String` | Always `'Europe/Istanbul'` today; carried as data, not assumed, so a future multi-region rollout doesn't require widening this type |
| `source` | `DailyGameSource` | `automatic` or `manual` |
| `createdBy` | `String?` | Admin username for a `manual` selection; `null` for `automatic` |
| `createdAt` | `DateTime` | When this selection was resolved/set |

`DailyGameConfig` holds the rotation's `epoch` (default `kDefaultDailyGameEpoch = DateTime.utc(2025)`),
kept as a single provider (`dailyGameConfigProvider` in `core_providers.dart`) rather than a
literal, so a future "change the epoch" admin capability or `--dart-define` override has one
obvious place to plug into.

## Timezone handling

Europe/Istanbul is treated as a **fixed UTC+3 offset**, not looked up from an IANA timezone
database — Turkey has observed permanent UTC+3 with no DST since 2016, so a fixed offset is
correct and avoids pulling in a full `timezone` package dependency. See
`packages/daily_game_domain/lib/src/domain/services/istanbul_calendar.dart`
(`istanbulUtcOffset`, `istanbulDateOnly`). If Turkey ever reintroduces DST, this constant is the
one place to revisit.

The app does not fully trust the device clock for "what day is it": `istanbulDateOnly(DateTime.now())`
is still device-clock-based today (there is no backend to fetch server time from yet — everything
is mocked), but it is isolated behind one provider (`istanbulTodayProvider`) specifically so a
future server-time source is a one-line change, not a refactor.

## Automatic rotation

`resolveAutomaticDailyGameId` (`packages/daily_game_domain/lib/src/domain/services/daily_rotation.dart`):

```dart
activeGameIdsInOrder[daysSinceEpoch(date, epoch) % activeGameIdsInOrder.length]
```

- `activeGameIdsInOrder` comes from `apps/game_app`'s `activeGamesInDailyRotationOrder`
  (`lib/features/games/catalogue/game_catalog.dart`) — every `GameCatalogEntry` has an explicit
  `dailyRotationOrder: int` field, sorted to build the rotation order. The rotation **never**
  relies on list-declaration order or a database's row order.
- Only `isPlayable` (active) games are included — an inactive, deleted, or access-restricted game
  can never be selected.
- Returns `null` instead of throwing when there are no active games — a real, renderable empty
  state, not a crash.
- Dart's `%` is non-negative for a positive divisor, so a date before the epoch still resolves
  without throwing.
- The active game count can change at any time without special handling — the formula simply
  re-indexes over whatever list is passed in on each call.

## Manual admin override

`MockDailyGameRepository` (`packages/daily_game_domain/lib/src/data/mock_daily_game_repository.dart`)
stores manual overrides as a single `Map<dateKey, DailyGameSelection>` (JSON, keyed by
`yyyy-MM-dd`, persisted through the injected `KeyValueStore`). Setting an override for a date
**overwrites** any existing entry for that date — this is what guarantees "at most one manual
selection per date" by construction; there is no separate conflict-detection code path.
`getDailyGame` checks the override map first and only falls through to the automatic formula when
no override exists for that date. Clearing an override for a date reverts it to the automatic
pick with no other side effects. A manual override can be scheduled for a future date, not just
today — the admin screen's date picker allows any date from today onward.

## Repository interface ("endpoint" shape)

```dart
abstract interface class DailyGameRepository {
  Future<DailyGameSelection?> getDailyGame({
    required List<String> activeGameIdsInOrder,
    DateTime? date,
  });
  Future<DailyGameSelection> setManualDailyGame({
    required DateTime date,
    required String gameId,
    required String createdBy,
  });
  Future<void> clearManualDailyGame(DateTime date);
  Future<DailyGameSelection?> getManualOverride(DateTime date);
}
```

Today's only implementation is `MockDailyGameRepository` (in-memory/`SharedPreferences`-backed,
per `docs/architecture.md` §4's repository pattern). A real backend adapter (e.g.
`SupabaseDailyGameRepository`) implements the same interface — no domain or presentation code
needs to change.

## App wiring (`apps/game_app`)

`apps/game_app/lib/app/providers/daily_game_providers.dart` is the single source of truth every
widget reads:

- `istanbulTodayProvider` — today's Istanbul calendar day, computed once until invalidated (not a
  ticking clock).
- `activeGameIdsInOrderProvider` — the active catalogue in rotation order (overridable in tests).
- `dailyGameProvider` (`FutureProvider<DailyGameSelection?>`) — watches both of the above and
  calls `dailyGameRepositoryProvider.getDailyGame(...)`. Both `DailyGameSection`'s Günün Oyunu
  card and its "Hemen Oyna" button watch this **one** provider — there is no separate client-side
  computation anywhere.
- `invalidateDailyGameIfDayChanged(WidgetRef ref)` — re-checks whether the Istanbul day has
  advanced and invalidates `istanbulTodayProvider` (which cascades to `dailyGameProvider`) if so.
  Called from `GameApp`'s `didChangeAppLifecycleState` on `AppLifecycleState.resumed` (see
  `apps/game_app/lib/app/game_app.dart`) — i.e. when the app returns to the foreground, not on a
  running timer, since a backgrounded/foregrounded app is the point a stale "today" is actually
  observable to the user.

Riverpod's `AsyncValue` keeps the last successfully-resolved value visible while a refresh is in
flight, which is also the mechanism in place for "if the API is unreachable, the previously
fetched data for today may be used in a controlled way" once a real backend exists — there is no
real network call to fail against yet.

### UI states

`DailyGameSection` (`apps/game_app/lib/features/home/presentation/widgets/daily_game_section.dart`)
handles all four states explicitly:

- **Loading** — a skeleton card + a disabled, loading "Hemen Oyna" button.
- **Data, game found** — the real `GameCard` + an enabled "Hemen Oyna" button, both keyed to the
  same `gameId`.
- **Data, `null` or an unknown `gameId`** (empty active catalogue, or a stored override/automatic
  pick pointing at a game no longer in the catalogue) — a clear "no game today" message block; the
  "Hemen Oyna" button stays visible but disabled rather than disappearing, so its position stays
  predictable.
- **Error** — the same message-block treatment as the empty state, never an unhandled exception.

Tapping "Hemen Oyna" preserves the existing `AuthGate.ensureAuthenticated` access-control gate —
a guest sees the same register/sign-in gate every other restricted action uses; an authenticated
user is pushed straight to the resolved game's route.

## Admin override screen (`apps/admin_app`)

`DailyGameOverrideScreen` (`apps/admin_app/lib/features/game_config/presentation/screens/daily_game_override_screen.dart`),
routed at `/game-config`, gated behind `AdminPermission.manageGameConfig` (same UI-convenience
role/permission model as every other admin module — see `moderation_domain`'s `AdminPermissions`
doc comment; there is no real backend to enforce this server-side yet). It shows:

- A date picker (today or any future date).
- What that date currently resolves to, and whether that's `automatic` or `manual`.
- A dropdown of active games and "Set as Günün Oyunu" / "Clear override" actions.

### Cross-app limitation (documented, not hidden)

`apps/admin_app` and `apps/game_app` are two separate Flutter applications with no shared backend
today — this is true for every admin capability (user bans, reports, ...), not something specific
to Daily Game. `admin_app`'s `dailyGameRepositoryProvider` and `game_app`'s are two independent
in-memory/`SharedPreferences` instances; an override set in the admin app does not live-sync to
the game app until a real backend exists. The repository contract and the admin screen are fully
real and exercised by tests either way — only the live cross-app wiring is pending a backend. The
admin screen's game picker (`game_catalog_reference.dart`) is a small hand-mirrored copy of
`game_app`'s catalogue ids/active flags for the same reason; a shared catalogue service is the
eventual fix (tracked in `docs/unresolved-decisions.md`).

## Analytics

See `docs/analytics-events.md`: `daily_game_viewed` (fires once per resolved-selection change,
carries `gameId`/`source`, never personal data) and `play_now_tapped` (fires on tap, before the
auth gate/navigation, carries `gameId`).

## Real player data, new games, and "game feel" widgets

A later pass ("oyun hissi" — game feel — upgrade) imported a real player/club/career dataset and
added three new playable games plus two shared presentation widgets used by every timed game. See
`docs/football-data.md` for the data import itself; this section covers the games and widgets.

### Shared widgets (`packages/design_system`)

- **`CircularCountdownRing`** (`circular_countdown_ring.dart`) — a depleting ring showing the
  remaining whole seconds in the center, turning solid red (a hard color cutover, not an animated
  fade) at 10 seconds or fewer. Stateless: the owning screen already owns a `Timer.periodic`
  ticking a `remaining` value down (the same pattern `one_club_players_screen.dart`'s timeout
  logic always used) and passes it in on every rebuild.
- **`StartCountdownOverlay`** (`start_countdown_overlay.dart`) — a full-screen "3, 2, 1, go"
  countdown shown once per game-screen visit (not per question — re-showing it on every "next
  question" tap would add friction, not game feel), 600ms per step, honors
  `MediaQuery.disableAnimations` by completing immediately with no motion.
- **`GameCard`** gained an optional `index` param (a large low-opacity watermark numeral behind
  the card's content) and switched its press feedback from `InkWell` to the same
  `GestureDetector` + `AnimatedScale` press-scale `GameButtonBase` already uses, for a consistent
  "game" feel across cards and buttons.
- **`BrandLogo`**'s filled tile now uses `AppColors.primaryGreenDark` instead of plain `AppColors.ink`,
  and it replaced `BrandWordmark` as the brand mark on Home's header and `AppShell`'s desktop
  sidebar (both previously plain text) — one consistent mark everywhere, matching Welcome/Login/Register.

Every timed new/existing game screen follows the same sequence: `StartCountdownOverlay` shown
first (this game's own `Timer` is **not** started until the overlay's `onFinished` fires, so the
countdown budget isn't burned while "3, 2, 1" is still on screen) → `CircularCountdownRing` driven
by that `Timer` → `timeOut()` on the controller if it reaches zero, scoring the same "no answer"
outcome a wrong/missing submission would. This is also why `career_breakpoint`'s time limit
changed from scoring-only to actively enforced (see its controller's `timeOut()`) — an unenforced
but visible countdown would be misleading UI.

### Team Intersection (`team_intersection`)

Show 5 real clubs; name a player who played for as many of them as possible.
`TeamIntersectionGenerator` (`packages/game_engine/lib/src/games/team_intersection/`) builds each
question **on-demand** from a live `FootballDataRepository` query (not an offline pre-baked-rounds
file): pick an eligible seed player (recognizability ≥ 4, played for ≥ 2 distinct real clubs — this
guarantees a scorable answer exists by construction), use up to 5 of their own clubs as the shown
set, fill any remaining slots with decoy clubs the player did *not* play for, then scan the whole
real player pool once for the objectively best-known answer (kept on the question for the
post-answer reveal only — never used to validate a submission). Answers are submitted by picking a
`FootballPlayer` from an autocomplete (see `PlayerGuessForm` below), not free text — the controller
then fetches *that* player's own career and computes the match count fresh, so the card and the
scoring can never disagree. Scoring (`TeamIntersectionScoringStrategy`): `{2:15, 3:40, 4:80, 5:150}`
base points by match count, +10 max speed bonus, **-5** for a submission matching fewer than 2 clubs
(including a timeout). 60s time limit.

### Guess the Player (`guess_player`)

5 fixed-order clues revealed one at a time on request (nationality → position → birth year → one
club → the full career route), each reveal costing points regardless of the eventual guess.
`GuessPlayerGenerator` picks an eligible real player (recognizability ≥ 4, known birth year, ≥ 2
career stops). Scoring: `max(100, 600 − revealedClueCount × 100)` on a correct guess, `0` on a
wrong guess or "reveal answer" give-up. **Untimed** — no `CircularCountdownRing`, matching the
mechanic (the player controls pacing by choosing when to reveal the next clue), not a timer.

### Missing Club (`missing_club`)

A player's real career route shown with one **interior** stop redacted (never the first or last —
redacting an endpoint leaves nothing to compare against) and 4 multiple-choice club options (1
correct + 3 distractors, none duplicating a club already visible elsewhere in the route).
`MissingClubGenerator` requires ≥ 3 *distinct*-club career stops (so an interior stop exists to
redact) and caps at 6 stops. Scoring reuses the existing `MultipleChoiceScoringStrategy` as-is —
answer is the chosen team's id, expected is the redacted stop's real team id. 20s time limit.

This is a **distinct game from `career_route`** (see `career_route_contract.dart`) — `career_route`
is a still-unimplemented, differently-scoped "Transfer Chain" concept (path-finding between two
players' team histories) that predates this work and remains `isPlayable: false`; Missing Club
gets its own catalogue entry (`missing_club`) and its own route (`/games/missing-club`), not a
reuse of `career_route`'s.

### Real data scoping (`isFromRealDataSource`)

All three new games call `isFromRealDataSource` (`packages/game_engine/lib/src/engine/real_data_filter.dart`)
to exclude the small fictional seed pool (`Riverside United`, etc.) from their player/team pools —
mixing an obviously-fake club or player name in among otherwise-real ones would read as a bug, not
game content. `career_breakpoint` deliberately does the opposite (it only ever draws from the
fictional pool, since that's the only one with `PlayerStatistics`), so this filter is opt-in per
generator, not applied globally in `MockFootballDataProvider`.

### `PlayerGuessForm` (`apps/game_app/lib/features/games/common/presentation/widgets/`)

A shared player-name-autocomplete-plus-submit-button widget used by both Team Intersection and
Guess the Player (their answer-submission UI is otherwise identical) — searches the already-fetched
`allFootballPlayersProvider` pool client-side (no repository round-trip per keystroke), capped to 8
suggestions sorted by `recognizability`. This is the one exception to this app's "each game owns
its screen/controller independently" convention — the autocomplete logic was substantial enough,
and identical enough between the two games, that duplicating it would have been the real
maintenance smell.

## Test coverage

- `packages/daily_game_domain/test/daily_rotation_test.dart` — rotation determinism, wraparound,
  month-boundary (Jan 31 → Feb 1) and year-boundary (Dec 31 → Jan 1) day advancement, pre-epoch
  dates, empty/changing catalogue sizes.
- `packages/daily_game_domain/test/mock_daily_game_repository_test.dart` — automatic resolution,
  inactive-game exclusion, manual override precedence, override replacement (no duplicate/
  conflicting selections), override scoping to its own date, override removal reverting to
  automatic, override persistence across a fresh repository instance sharing the same store, and
  day-change/"after midnight" resolution (including a device-local instant that's already past
  midnight in Istanbul).
- `apps/game_app/test/features/home/home_screen_test.dart` — the old "welcome back" text is gone,
  the single-screen layout doesn't scroll or overflow on a small device, the guest/authenticated
  header states, the Günün Oyunu card and "Hemen Oyna" button always resolving to the same game
  (both automatic and manual-override selections), the empty state, and the guest auth-gate path.
- `apps/admin_app/test/features/game_config/daily_game_override_screen_test.dart` — setting a
  manual override, it taking priority and recording who set it, clearing it reverting to
  automatic, and a read-only admin being unable to reach `/game-config` (neither the sidebar link
  nor a direct `router.go`).
- `packages/game_engine/test/team_intersection_generator_test.dart`,
  `guess_player_generator_test.dart`, `missing_club_generator_test.dart` — determinism, eligibility
  gating, real-data-only scoping, scoring-table edge cases, and (Missing Club) that no distractor
  duplicates a club already visible in the route.
- `apps/game_app/test/features/games/timed_game_screens_test.dart`,
  `team_intersection/team_intersection_screen_test.dart`,
  `guess_player/guess_player_screen_test.dart`, `missing_club/missing_club_screen_test.dart` — the
  start overlay always precedes the ring, the ring only starts ticking after the overlay finishes,
  timing out locks the round at the "no answer" outcome, and (Team Intersection/Guess the Player)
  submitting a known-correct player via the autocomplete scores it correctly.

## Known limitations / follow-ups

- No real backend: the "server time" and "cross-app live sync" points above are the two biggest
  gaps once a backend is selected (tracked in `docs/roadmap.md`).
- `invalidateDailyGameIfDayChanged`'s day-change *detection* is unit-tested at the repository
  layer (`mock_daily_game_repository_test.dart`'s day-change tests); the provider-level function
  itself calls `DateTime.now()` directly rather than an injected clock, so a true "app left open
  across real midnight" integration test isn't practical without introducing a clock abstraction —
  a candidate follow-up if that becomes worth the added indirection.
