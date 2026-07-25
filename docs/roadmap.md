# Roadmap

## Implemented now

- Melos monorepo workspace (apps/, packages/, backend_contracts/, tools/, docs/)
- Design system: tokens, light/dark theme, buttons/inputs/cards/dialogs/bottom-sheets, loading/empty/error
  states, Avatar, Badge, StatCard, GameCard, LeaderboardRow, ResponsivePageContainer, ComingSoonPlaceholder
- Localization infra (`flutter gen-l10n`) with Turkish + English fully translated; 10 more locales
  architecturally prepared (empty ARB catalogs)
- Environment configuration (`EnvConfig`, `--dart-define`-based, no `.env` at runtime)
- Splash → device language detection → language popup → Welcome flow
- Guest mode (browse everything, gated actions via `AuthGate`)
- Auth: email/username+password register & sign in, Google/Apple UI buttons wired to the same mock
  repository, persistent mock session, password reset UI, email verification reminder (dismissible,
  re-shows after a cooldown, not an infinite loop)
- Username validation + normalization + reserved-word filtering + 30-day change-cooldown policy (change
  UI itself not wired to a screen yet)
- Dev-only 10-digit player ID generator with collision handling
- On-demand favorite-team editor in Profile (not a mandatory onboarding step); interests has no UI
  entry point today
- 10-step data-driven interactive tutorial, shown once per account and again exactly once per
  tutorial content version bump (skip, replay from Settings) — real app screens render dimmed
  behind each step instead of a static image
- Single-screen Home (no scrolling): `Üçikibir!` wordmark + tappable profile header card, a wallet
  cluster (ticket/energy totals, routes to Market), a gradient hero-styled Günün Oyunu (Daily
  Game) card, an energy card, an Unranked/Ranked mode selector, and a "Hemen Oyna" button — see
  `docs/daily-game.md` and `docs/economy.md`
- Günün Oyunu (Daily Game) system: deterministic Europe/Istanbul daily rotation across active
  games (`packages/daily_game_domain`), admin manual override taking priority over rotation, one
  shared `dailyGameProvider` driving both the card and the button — see `docs/daily-game.md`
- Game catalogue (10 games: 6 playable, 4 preview)
- 6 playable mock games: Transfer Detective, One-Club Players, Career Breakpoint, Team
  Intersection, Guess the Player, Missing Club (the latter 3 are real-football-data games built on
  a real, Wikidata-sourced player/club/career import — see `docs/football-data.md` and
  `docs/daily-game.md`'s "Real player data, new games, and 'game feel' widgets" section)
- Shared "game feel" widgets: `CircularCountdownRing` (a depleting, red-under-10s countdown ring)
  and `StartCountdownOverlay` (a "3, 2, 1, go" overlay shown once per game-screen visit), used by
  every timed game; `career_breakpoint`'s time limit is now actively enforced (previously
  scoring-only)
- Profile screen: editable display name/avatar/favorite team/language, a real 6-slot badge
  showcase (`achievement_domain`, left/right-flanking on wide viewports, 3+3 stacked on narrow
  ones), Ranked/Tournament Elo + match stats, a tappable "Unverified" badge reserving a seam for
  future phone verification, social links + a "rate us" card + a footer (all config-driven), a
  dismissible email-verification reward card, and a labeled placeholder for match history — see
  `docs/profile.md`
- Avatar upload (`profile_domain`'s `AvatarSource`/`updateAvatar`): JPEG/PNG only, 500 KB cap,
  validated twice (picker UI + repository), stored as a size-capped inline `data:` URL (no real
  object storage yet); or one of 8 app-owned preset icons — never a real, unlicensed club crest —
  see `docs/profile.md`
- Settings: language change, light/dark/system theme (persisted; the pre-auth Welcome/Register/
  Sign-in screens stay light-only regardless — see `docs/unresolved-decisions.md`), tutorial
  replay, sign out
- Responsive shell (bottom nav / rail / sidebar) driven by one shared destination list
- Admin app shell: mock login, role/permission model (8 roles), role-filtered sidebar, mock dashboard,
  mock user list, mock report list, a real Game Configuration screen (manual Günün Oyunu override —
  see `docs/daily-game.md`), 11 remaining scaffolded module placeholders
- Analytics abstraction with 29 typed events, privacy-forbidden-key validation, debug + no-op adapters
- Tournament ticket economy (`packages/tournament_domain`): ledger-style balance split into a
  daily-free pool (3/day, idempotent per Europe/Istanbul day, non-additive) and a persistent pool
  (purchased/reward/email-verification, survives the daily reset); spend draws free-before-persistent
  and is idempotent per request — see `docs/economy.md`
- Energy system (new `packages/energy_domain`): 20-cap resource (40 for Gold members), 2/4 energy
  per unranked/ranked match, sequential 1-per-30-minute regeneration, idempotent spend/refund/
  grant, a rewarded-ad top-up (`app_core`'s `RewardedAdAdapter`, dev-only mock + a safe
  "unavailable" default) — see `docs/economy.md`
- Purchases + Gold membership (new `packages/store_domain`): a `PurchaseAdapter` seam (dev-only
  mock + a safe "unavailable" default, same convention as ads) backing real energy-pack/ticket-
  pack/Gold-membership purchases, idempotent on the store-issued transaction id, routed into
  `energy_domain`/`tournament_domain`/Gold entitlement by one `PurchaseRepository` — no real store
  is connected yet, see `docs/unresolved-decisions.md`
- Market screen (`apps/game_app`, replaces the former `/market` placeholder): real ticket/energy/
  Gold sections with purchase tiles (bigger packs priced cheaper per unit), a ticket-balance
  breakdown and "earn more" section, and an energy cross-link — ticket purchase tiles stay
  disabled/"coming soon" behind a feature flag until tournaments launch; energy and Gold purchases
  are live-testable in development today — see `docs/economy.md`
- Ranked/unranked matches (`apps/game_app/lib/features/matches/`): a match lobby that pairs the
  user via `realtime_domain`'s existing room/bot-simulator system (now actually wired to UI, not
  just scaffolded), spends the already-built energy costs, plays the existing unmodified
  single-player game screens, and settles the result — see `docs/matches-and-rating.md`
- Dual Elo rating system (`packages/leaderboard_domain`): independent Ranked Elo and Tournament Elo
  ledgers, a delta-based `EloDeltaStrategy` (`RankedEloStrategy`/`TournamentEloStrategy`/
  `UnrankedNoRatingStrategy`) with a configurable, bounded score-margin multiplier, idempotent
  match settlement (`MatchSettlementRepository`) — see `docs/matches-and-rating.md`
- Tournament screen (`apps/game_app`, replaces the former `/tournament` placeholder): a real
  "Tournaments Coming Soon" screen showing the user's ticket balance and Tournament Elo, with a
  disabled join button — actual tournament entry/gameplay is still not built (see Post-MVP)
- Games catalogue grid redesign: a firmer 2-column layout (1-column fallback on narrow widths),
  richer `GameCard`s with a duration chip, a personal-best-score chip (sourced from the match
  ledger above), and a 3-state `active`/`locked`/`comingSoon` status
- CI-ready command set (`dart format`, `flutter analyze`, `flutter test`, `flutter build web`,
  `flutter build apk --debug`) all passing as of this build

## Scaffolded now (contracts + mocks, no UI)

- `social_domain`: friends, invites, blocking, recent opponents
- `leaderboard_domain`: `RatingStrategy` interface (the legacy, unrelated-to-Elo-settlement one),
  mock fixed leaderboard
- `achievement_domain`: the `Achievement`/`AchievementProgress`/`ThresholdAchievementRuleEngine`
  progress-tracking side is still not wired to real gameplay events (the badge/showcase side is
  now real — see `docs/profile.md`)
- `clan_domain`: clans (max 10, configurable), `ClanScoringStrategy` interface
- `tournament_domain`: tournament entry/reward-distribution UI (the ticket economy itself is now
  implemented — see above)
- `notification_domain`: in-app messages, announcements
- `moderation_domain`: reports, bans, admin role/permission model
- `football_data`: provider-independent contract + fictional mock seed data
- `game_engine`: contract-only placeholders for Career Route, Know the Value, Market Turbulence,
  Formation Master

## Month-one MVP (recommended next)

1. Wire `question_answered` / `game_abandoned` analytics events into the 3 playable games
2. Username change screen (policy + validator already exist, UI does not)
3. Wire real gameplay events into `achievement_domain`'s progress-tracking/rule-engine side, so
   badge awards stop being the same fixed 3-of-6 for every user
4. Friends UI on top of `social_domain`'s existing mock repository
5. A real Leaderboard screen (not just the Home preview) using `leaderboard_domain`
6. Formation Master as a 4th playable game (mock data structure exists)
7. Custom lint rule enforcing "no `package:flutter` import under a `domain/` folder" (currently a
   documented convention, not tool-enforced)

## Post-MVP

- Clan matches, clan leaderboard, clan badges, clan moderation UI
- Tournament entry UI + reward distribution
- Push notifications (real FCM/APNs integration)
- Full admin CRUD for Bans, Achievements, Badges, Questions, Notifications, Announcements,
  Tournaments, Tickets, Analytics, Audit Logs (all currently placeholder routes — Game
  Configuration is no longer in this list; it has a real screen, see `docs/daily-game.md`)
- Career Route / Transfer Chain playable implementation
- Season system

## Requires an external provider decision

- Backend/database (auth, profile, realtime, everything currently mocked)
- Football data provider (Opta / API-Football / Sportmonks / other) — see `docs/football-data.md`;
  partially superseded for text data only (real player/club/career import from Wikidata), still
  needed for crests/photos/market-value/a verified production feed
- Push notification provider (FCM or platform-native)
- Analytics provider (Firebase Analytics / Amplitude / PostHog / other)
- Error tracking provider (Sentry / Crashlytics / other)
- Realtime transport (Supabase Realtime / Firebase / raw WebSocket / other)
- Rewarded ad provider (AdMob / Unity Ads / other) — see `docs/economy.md`
- Payment/IAP provider for ticket purchases and Gold membership — see `docs/economy.md`

## Requires a legal/licensing decision

- Know the Value and Market Turbulence games: need a licensed player market-value data source
- Any real player photo or club crest: needs licensed image rights (current placeholders are
  generated, not fetched)
- Minimum age policy for registration — see `docs/unresolved-decisions.md`
- Final rating algorithm (Elo vs. Glicko-2 vs. other) — see `docs/unresolved-decisions.md`
