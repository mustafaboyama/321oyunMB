# Unresolved Product Decisions

These are decisions the team needs to make — this codebase deliberately does not hardcode an
answer, and instead exposes a configurable abstraction so the eventual decision is a
configuration change, not a rewrite.

## Minimum age policy

Spec §14 explicitly says: "Do not hardcode final underage restrictions without a product
decision." `auth_domain`'s `AgePolicy` has a `minimumAge` field that defaults to `null` (no
restriction enforced beyond "not a future date, not implausibly old"). **Decision needed:** what,
if any, minimum age applies to registration, and what happens to a rejected registrant (hard
block vs. restricted mode).

## Rating algorithm

Spec §24 explicitly says: "Do not hardcode classic ELO as the only option." `leaderboard_domain`'s
`RatingStrategy` interface has one reference implementation (`SimpleEloRatingStrategy`) purely so
the interface is exercisable — it is not an endorsement. **Decision needed:** Elo, Glicko-2,
TrueSkill, or a custom system, and separately whether general/per-game/seasonal/tournament ratings
all use the same algorithm or different ones.

## Clan scoring formula

Spec §22 explicitly says: "Do not implement a simple sum of player ELO as the final clan scoring
algorithm." `clan_domain`'s `ClanScoringStrategy` interface has one reference implementation
(average, not sum, of member ratings) purely to exercise the interface. **Decision needed:** the
real formula, and whether it should reward activity/participation in addition to raw rating.

## Ticket economy numbers

`tournament_domain`'s `TicketEconomyConfig` defaults to 3 free tickets/day (spec's example number).
**Decision needed:** final daily amount, purchase pricing/tiers, and per-tournament-room entry
costs (spec §29: "different tournament rooms may require different ticket amounts").

## Backend provider

No backend has been selected (Supabase, Firebase, a custom service, or something else). Every
repository interface in this codebase is written so this choice doesn't require touching domain
or presentation code — but it is the single highest-impact unresolved decision, since it also
determines the realtime transport (§ below) and how player-ID uniqueness (§ below) is enforced.

## Football data provider

No licensed football data provider has been selected (Opta, API-Football, Sportmonks, or other).
Until one is, Know the Value and Market Turbulence remain contract-only, and the 3 playable games
run on fictional seed data. See `docs/football-data.md`.

## Realtime transport

No realtime provider has been selected (Supabase Realtime, Firebase, a raw WebSocket service, or
other). `realtime_domain`'s local two-bot-player mock proves out the room-lifecycle contract but
has no network code. See `docs/game-rules.md`.

## Public player ID generation authority

Spec §12: "The 10-digit ID generation must be performed or validated by the backend in
production." The current `DevPlayerIdGenerator` is explicitly development-only. **Decision
needed:** once a backend is chosen, whether ID generation happens in application code, a database
sequence/function, or a dedicated ID service — and the collision-retry policy at production scale.

## Email verification gating

Spec §13 says verification does not block access today, but "make the behavior configurable in
case online or financial features later require verification." `EmailVerificationReminderPolicy`
is deliberately just a reminder-cadence policy today, with no gating logic anywhere.
**Decision needed:** which future features (ranked play, tournament entry, ticket purchase) should
require a verified email, if any.

## Admin panel authentication

`apps/admin_app` has a mock login with no password check. **Decision needed:** how admin
operators actually authenticate in production (SSO, dedicated backend auth, IP allowlisting) —
this must be resolved before the admin app is ever deployed anywhere reachable, per
`docs/security.md`.
