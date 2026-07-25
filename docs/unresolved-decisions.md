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
the interface is exercisable — it is not an endorsement. **Partially resolved for Ranked/Tournament
matches**: both now use a delta-based Elo (`EloDeltaStrategy`/`RankedEloStrategy`/
`TournamentEloStrategy`, distinct from the untouched `RatingStrategy` above) with independently
configured K-factors — see `docs/matches-and-rating.md`. **Still open:** whether Elo is the
long-term choice over Glicko-2/TrueSkill, the exact K-factors and margin-multiplier tiers (both
currently the spec's example numbers, not a final product decision), and whether a future
per-game/seasonal rating (`Profile.perGameRatings`/`seasonRatings`, both still placeholders) should
reuse this same delta-based approach or something else.

## Anti-collusion / rating-farming detection

`docs/matches-and-rating.md` documents this explicitly: nothing in this mock-only app can detect or
prevent two accounts repeatedly playing each other to farm Elo. Real detection requires
server-side pattern analysis across many matches/accounts — out of scope until a real backend
exists. **Decision needed:** what farming-detection heuristics (rematch-rate limits, opponent
diversity requirements, etc.) a real backend should apply, and what the consequence of a detected
pattern should be (rating rollback, a temporary ranked-play restriction, a manual review queue).

## Clan scoring formula

Spec §22 explicitly says: "Do not implement a simple sum of player ELO as the final clan scoring
algorithm." `clan_domain`'s `ClanScoringStrategy` interface has one reference implementation
(average, not sum, of member ratings) purely to exercise the interface. **Decision needed:** the
real formula, and whether it should reward activity/participation in addition to raw rating.

## Ticket economy numbers

`tournament_domain`'s `TicketEconomyConfig` defaults to 3 free tickets/day (spec's example number)
and 1 bonus ticket for verifying an email address (`emailVerificationRewardTickets` — the
placeholder "+1 ekstra bilet" copy in `EmailVerificationCard` reads this value, never a hardcoded
literal). **Decision needed:** final daily amount, the email-verification bonus amount, purchase
pricing/tiers, and per-tournament-room entry costs (spec §29: "different tournament rooms may
require different ticket amounts"). Real-money ticket purchase itself has no UI beyond a
"coming soon" panel on the Market screen — see "Backend provider" and "Payment provider" below.

## Energy economy numbers

`energy_domain`'s `EnergyEconomyConfig` defaults to the product spec's example numbers (max 20,
Gold max 40, unranked match = 2, ranked match = 4, +4 per completed rewarded ad, one point every
30 minutes) — see `docs/economy.md`. **Decision needed:** final numbers, and whether
ranked/unranked costs should ever change per game rather than being global constants. Gold
membership purchase/entitlement is now implemented end-to-end (`packages/store_domain`) against
the mock purchase adapter — see "Payment provider" below for what's still actually unresolved.

## Payment provider

No **real** payment/IAP provider has been selected (App Store/Play Store IAP, Stripe, or other).
`packages/store_domain`'s `PurchaseAdapter` interface has two adapters, matching
`RewardedAdAdapter`'s convention: `MockPurchaseAdapter` (development-only, always completes) and
`UnavailablePurchaseAdapter` (the safe default everywhere else — always reports "not available,"
never a fabricated successful purchase). Energy packs, ticket packs, and Gold membership all route
through this same adapter + `MockPurchaseRepository`, so the full purchase→grant flow (including
idempotency on the store-issued transaction id) is real and testable in development — only the
adapter's connection to an actual store is missing. Real-money ticket purchase additionally stays
behind `market_screen.dart`'s `tournamentPurchasesEnabled` flag (`false`) until tournaments
themselves launch. **Decision needed:** which store SDK(s) to integrate, and when to flip
`tournamentPurchasesEnabled`.

## Rewarded ad provider

No rewarded-ad SDK has been selected (AdMob, Unity Ads, or other). `app_core`'s `RewardedAdAdapter`
interface has two adapters today: `MockRewardedAdAdapter` (development-only, always succeeds after
a short simulated delay — never wired into a non-development build) and
`UnavailableRewardedAdAdapter` (the safe default everywhere else, always reports "not available"
rather than fabricating a successful ad). **Decision needed:** which provider, and the real
placement/mediation configuration once chosen.

## Backend provider

No backend has been selected (Supabase, Firebase, a custom service, or something else). Every
repository interface in this codebase is written so this choice doesn't require touching domain
or presentation code — but it is the single highest-impact unresolved decision, since it also
determines the realtime transport (§ below) and how player-ID uniqueness (§ below) is enforced.

## Football data provider

No licensed football data provider has been selected (Opta, API-Football, Sportmonks, or other).
**Partially superseded**: player/club/career *text* data is now real (2,444 players, 25 clubs,
Wikidata-sourced, CC0-licensed) rather than fictional — see `docs/football-data.md`. This does
not resolve the underlying decision: Know the Value and Market Turbulence still need market-value
data Wikidata doesn't have and remain contract-only, no crests/photos are imported, and every real
entity stays `verificationStatus: unverified` — a licensed feed is still needed before any of this
is production-appropriate.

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

The reminder now carries a one-time ticket reward for verifying (`EmailVerificationCard`, in
Profile) — granting is idempotent (`TournamentRepository.grantEmailVerificationReward`, guarded by
a dedicated `TicketTransactionType.emailVerificationReward` ledger entry so a duplicate link click,
a retried request, or the app simply reopening can never grant it twice), but there is still no
real mail service: nothing here can distinguish "verified" from "claims to be verified" until a
real backend issues and validates the verification link itself. Until then, `AuthUser.emailVerified`
only ever flips to `true` via the mock's own (fake, dev-only) sign-up path — see
`docs/authentication.md`.

## Shared game catalogue between `game_app` and `admin_app`

`apps/admin_app`'s Game Configuration screen (manual Günün Oyunu override — see
`docs/daily-game.md`) needs to know the game catalogue's ids/labels/active flags, but the two apps
share no backend or package for this today. `game_catalog_reference.dart` is a small,
explicitly-documented hand-mirrored copy of `game_app`'s real catalogue
(`apps/game_app/lib/features/games/catalogue/game_catalog.dart`), kept in sync by hand.
**Decision needed:** once a backend exists, whether the catalogue moves to a shared `data`
package/service both apps read from, or stays app-owned with an admin API endpoint the other app
calls. The same gap applies to the manual override itself: an admin's selection in `admin_app`
does not live-sync to `game_app` until a real backend exists.

## Dark theme on pre-auth screens

`game_app.dart` now follows the user's real `themeMode` choice (Settings → Light/Dark/Use system,
persisted via `ThemeModeController`) everywhere **except** `/welcome`, `/register`, and `/sign-in`,
which are wrapped in `LightThemeScope` and always render light — their `GameBackground` decoration
is light-only by design (`AppColors` has no dark variant for it). **Decision needed:** whether
`GameBackground` should eventually get a real dark variant so these three screens can follow the
user's preference too, or whether staying light there is an acceptable permanent product choice.

## Admin panel authentication

`apps/admin_app` has a mock login with no password check. **Decision needed:** how admin
operators actually authenticate in production (SSO, dedicated backend auth, IP allowlisting) —
this must be resolved before the admin app is ever deployed anywhere reachable, per
`docs/security.md`.
