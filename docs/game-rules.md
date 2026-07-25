# Game Rules & Engine

## Shared engine (`packages/game_engine`, pure Dart)

Provider-independent primitives used by every game mode, present or future:

- **Question types**: yes/no, multiple choice, drag-and-drop/ordering, text/numeric estimate.
- **Scoring strategies**: exact-match accuracy, speed bonus (time-remaining-weighted), partial
  scoring (e.g. 2 of 3 correct in an ordering task), closest-estimate scoring (numeric distance
  from the true value, with a configurable decay curve).
- **Match/session contracts**: `MatchSeed` (deterministic RNG seed so both players in a future
  online match see the same question order), `MatchState`, `ReconnectionState`,
  `GameResult` (never computed as final client-side for anything ranked — see
  `docs/security.md`).
- Match/question/scoring primitives are pure functions with no knowledge of realtime transport —
  `packages/realtime_domain` (see below) depends on `game_engine` for these, not the other way
  around, so the scoring logic used by a future 1v1 online match is identical to the logic used
  by single-player practice today.

## Realtime (`packages/realtime_domain`)

`RealtimeGameRepository` interface (create/join/leave room, ready state, start countdown, match
start, question delivery, answer submission, state sync, reconnection, completion, result
validation — spec §28) plus `LocalTwoPlayerSimulatorRealtimeGameRepository`, a mock that runs a
second "bot" player entirely on-device (using `game_engine`'s scoring for the bot's answers) so
1v1 UI can be built and tested before any real realtime backend exists. No WebSocket/Supabase
Realtime/Firebase provider is selected yet — see `docs/unresolved-decisions.md`.

## Games implemented as playable now (local, mock data only)

### Transfer Detective
Show a player's career teams (crest placeholders, §"Crests / images" in `docs/football-data.md`)
in shuffled order; the user places them into chronological order. Scored via the ordering
partial-scoring strategy. `packages/game_engine/lib/src/games/transfer_detective/`.

### One-Club Players (Fast Yes/No Quiz)
Three-second yes/no prompts ("Did this player spend their entire career at one club?"). Scored
via yes/no accuracy + speed bonus. `packages/game_engine/lib/src/games/one_club_players/`.

### Career Breakpoint (Statistical Estimation)
User estimates a stat (career appearances, goals, assists, years, or a specific club's tally) for
a mock player; scored via closest-estimate scoring. `packages/game_engine/lib/src/games/career_breakpoint/`.

All three use `MockFootballDataProvider` seed data only — see `docs/football-data.md` for why.

## Games scaffolded as contract-only (not playable yet)

- **Career Route / Transfer Chain**: `packages/game_engine/lib/src/games/career_route/` —
  entities + rule-configuration model (variable path length, multiple valid paths, time limits,
  youth/loan/national-team inclusion policies) exist; no path-finding/validation engine yet.
- **Know the Value**: contract + placeholder only — spec explicitly blocks real implementation
  until a licensed market-value data source is selected (`docs/unresolved-decisions.md`).
- **Market Turbulence**: same — contract + placeholder only, licensed data required.
- **Formation Master**: entity + mock lineup data structure exists; no playable UI yet.

## Server-authoritative result contract

Every `GameResult` produced by the mock local engine today is scoped to **single-player/offline
practice only**. `docs/security.md` states explicitly: once any online/ranked mode exists, the
client submits *inputs* (answers, timestamps), never a final score/rating/win-loss — the engine
interfaces here are written so a future server can run the exact same scoring-strategy classes
(they are pure functions of `(question, answer, elapsedTime) -> score`, no I/O, no client-only
state) to validate or recompute results itself.
