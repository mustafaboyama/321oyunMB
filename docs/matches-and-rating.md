# Ranked/unranked matches and the dual-Elo rating system

## Overview

Two match modes, one settlement pipeline: **Unranked** (2 energy, never touches any rating) and
**Ranked** (4 energy, affects only Ranked Elo). A third mode, **Tournament**, exists in the same
enum and settlement code path today purely so the infrastructure is ready — tournaments themselves
aren't playable yet (see `docs/roadmap.md`). Both real match modes reuse the existing bot-simulated
room/lobby system (`packages/realtime_domain`) for pairing rather than a second parallel
multiplayer stack, and both reuse the energy spend/refund pattern already built for the Daily Game
(`docs/economy.md`).

## Two independent Elo tracks

`packages/leaderboard_domain` owns `RatingType.ranked` and `RatingType.tournament` as fully
separate ledgers — never a single combined value, never the same storage column. Like tickets and
energy, current rating is **not** a `Profile` field; it's derived by folding a user's
`RatingTransaction` history for one `RatingType` (baseline 1000 + sum of every recorded delta),
read via `apps/game_app`'s `rankedEloProvider`/`tournamentEloProvider`. This mirrors the same
"keep resource state out of `Profile`, ledger-backed elsewhere" precedent already established for
tickets and energy, and for the same reason: a `Profile.generalRating` field that nothing writes to
would silently go stale the moment real Elo tracking existed anywhere else.

## Delta-based Elo, not absolute-rating Elo

`leaderboard_domain`'s pre-existing `RatingStrategy`/`SimpleEloRatingStrategy` return an *absolute*
new rating and are untouched — match settlement uses a new, separate `EloDeltaStrategy` interface
instead, because a margin multiplier and an exactly-symmetric zero-sum change are much easier to
express as a *delta*:

```dart
abstract interface class EloDeltaStrategy {
  RatingType? get ratingType; // null = UnrankedNoRatingStrategy — touches nothing
  int computeDelta({required int playerRating, required int opponentRating,
      required double actualScore, required double marginMultiplier});
}
```

`RankedEloStrategy`/`TournamentEloStrategy` both compute the standard
`K × (actualScore − expectedScore) × marginMultiplier`, each with its own configured K-factor
(`EloConfig.rankedKFactor`/`tournamentKFactor`, both default 32). `UnrankedNoRatingStrategy` always
returns `0` and its `ratingType` is `null` — the settlement repository uses that `null` as the
signal to skip writing a `RatingTransaction` at all for unranked matches, so the ledger stays
meaningful (unranked play never shows up as a zero-delta rating event).

**Symmetric zero-sum**: the winner's delta is computed once from the formula; the loser's delta is
that value negated, not independently recomputed from the loser's own expected score (which would
drift from the winner's by a rounding unit). Draws are the one case where both sides' deltas are
computed independently (`actualScore = 0.5` for both) — the Elo formula's own symmetry keeps them
close but not guaranteed byte-identical, which is an accepted, documented tradeoff.

## Score-margin multiplier

The product spec's illustrative example (a "3-0 beats 3-1 beats 3-2" best-of-scoreline framing)
doesn't literally apply here — every mini-game in this app produces a single numeric point score,
not a sets record. `EloConfig.marginTiers` instead buckets on **relative score margin**:

```dart
double relativeMargin({required int winnerScore, required int loserScore}) =>
    winnerScore <= 0 ? 0 : ((winnerScore - loserScore) / winnerScore).clamp(0.0, 1.0);
```

Default tiers: margin ≤ 0.34 → 1.00×, ≤ 0.67 → 1.15×, else → 1.30× — a bigger win yields more Elo,
capped at 1.30×, never unlimited. Never hardcoded inline — always read from `EloConfig`, injected
via `eloConfigProvider`.

## Idempotent, "transactional" settlement

`MatchSettlementRepository.settleMatch`/`abandonMatch`/`cancelMatch` all scan for an existing
`MatchRecord` by `matchId` **before** any mutation — a retried call with the same `matchId` returns
the already-produced record unchanged, exactly mirroring `MockEnergyRepository`'s
requestId-scan-before-mutate pattern. "Transactional" means the same thing it already means
elsewhere in this mock-only codebase: the idempotency check happens first, and the whole
compute→apply→record sequence runs synchronously with no `await` gap in between — not a real
database transaction, since there is no real database here yet.

Special cases, each represented by `MatchRecordOutcome`:
- **`decisive`** — the normal win/loss path, margin multiplier applied.
- **`draw`** — both sides get the `actualScore = 0.5` treatment, neutral (1.0×) multiplier.
- **`abandoned`** — the non-abandoning side wins outright at a neutral multiplier (no real score to
  measure a margin from when the match never finished); used for forfeits and — since this mock app
  has no real network layer to distinguish the two — disconnects as well.
- **`cancelled`** — no rating change for either side at all, but `matchId` is still consumed (a
  `MatchRecord` is still written) so a cancelled match can never later be settled for real.

**Known, documented limitation**: nothing here can prevent two accounts repeatedly playing each
other to farm rating (collusion). Real anti-abuse detection requires server-side pattern analysis
across many matches/accounts, which doesn't exist in a mock-only app with no real backend — this is
called out explicitly rather than papered over with a fake heuristic.

## The match lobby (`apps/game_app/lib/features/matches/`)

`RealtimeGameRepository` (room creation, bot pairing, ready-up, `RoomPhase` transitions) is reused
completely unmodified, for exactly what it already does well: pairing. `MatchLobbyScreen` creates a
room, readies up once it's full, and shows the existing `StartCountdownOverlay` once the room
reaches `RoomPhase.countdown`/`inProgress`. It does **not** route individual questions through
`RealtimeGameRepository.submitAnswer` — that per-question, correct/incorrect-only API doesn't fit
this app's varied per-game point-scoring formulas, and wiring it in would have required modifying
all 6 existing single-player game screens, which stay completely untouched. Instead:

1. Once pairing is ready, the lobby pushes the **existing, unmodified** single-player screen for
   the chosen game (`context.push(targetRoute)`) — the lobby screen stays mounted underneath.
2. It observes that screen's own `ScoreResult` from the outside, via `watchGameResult` (a
   `gameId`-keyed switch over the 6 already-registered controller providers) — no changes to any of
   the 6 games' controllers.
3. A synthetic "opponent" score is generated (`synthetic_opponent_score.dart`) — a
   DEVELOPMENT-ONLY, deterministic (seeded from the room's own `MatchSeed`) stand-in, since the
   only real/near-real opponent today is the bot simulator, and its scoring model doesn't map onto
   this app's mini-games.
4. `MatchSettlementRepository.settleMatch` and `ProfileRepository.recordMatchResult` are called;
   the result surfaces once the user navigates back from the game screen to the (still-mounted)
   lobby screen.

Energy: spent by `DailyGameSection._play()` exactly as before (the previous phase's pattern,
untouched), but its success branch now navigates to the lobby instead of the game screen directly.
The lobby owns refunding that same `requestId`/`matchId` if pairing is cancelled before a match
starts.

## Profile stats

`Profile.totalMatches`/`wins`/`losses`/`draws`/`winRate` are reused as-is (all match modes,
including unranked, increment them — spec: unranked matches still count toward win/loss stats). New
additions: `Profile.totalPoints` (cumulative raw score across every settled match) and a
`lossRate` getter mirroring `winRate`. `ProfileRepository.recordMatchResult` is the new write path
that increments these — the one genuinely missing piece this phase filled in, since no prior method
on that interface ever mutated rating/match stats.
