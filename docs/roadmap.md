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
- Optional favorite-team and interests onboarding steps
- 10-step data-driven interactive tutorial (skip, replay from Settings)
- Home screen with 12 independently-configurable sections
- Game catalogue (7 games: 3 playable, 4 preview)
- 3 playable mock games: Transfer Detective, One-Club Players, Career Breakpoint
- Profile screen (editable display name/favorite team/language, mock stats, labeled placeholders for
  badges/match history)
- Settings (language change, tutorial replay, sign out)
- Responsive shell (bottom nav / rail / sidebar) driven by one shared destination list
- Admin app shell: mock login, role/permission model (8 roles), role-filtered sidebar, mock dashboard,
  mock user list, mock report list, 12 scaffolded module placeholders
- Analytics abstraction with 27 typed events, privacy-forbidden-key validation, debug + no-op adapters
- CI-ready command set (`dart format`, `flutter analyze`, `flutter test`, `flutter build web`,
  `flutter build apk --debug`) all passing as of this build

## Scaffolded now (contracts + mocks, no UI)

- `social_domain`: friends, invites, blocking, recent opponents
- `leaderboard_domain`: `RatingStrategy` interface, mock fixed leaderboard
- `achievement_domain`: achievements/badges + rule-engine interface
- `clan_domain`: clans (max 10, configurable), `ClanScoringStrategy` interface
- `tournament_domain`: tournaments, ledger-style ticket economy
- `notification_domain`: in-app messages, announcements
- `moderation_domain`: reports, bans, admin role/permission model
- `realtime_domain`: full room lifecycle contract + a working local two-bot-player simulator
- `football_data`: provider-independent contract + fictional mock seed data
- `game_engine`: contract-only placeholders for Career Route, Know the Value, Market Turbulence,
  Formation Master

## Month-one MVP (recommended next)

1. Wire `question_answered` / `game_abandoned` analytics events into the 3 playable games
2. Username change screen (policy + validator already exist, UI does not)
3. Badge showcase UI on profile (domain model exists, empty by design)
4. Friends UI on top of `social_domain`'s existing mock repository
5. A real Leaderboard screen (not just the Home preview) using `leaderboard_domain`
6. Formation Master as a 4th playable game (mock data structure exists)
7. Custom lint rule enforcing "no `package:flutter` import under a `domain/` folder" (currently a
   documented convention, not tool-enforced)

## Post-MVP

- Clan matches, clan leaderboard, clan badges, clan moderation UI
- Tournament entry UI + reward distribution
- Push notifications (real FCM/APNs integration)
- Full admin CRUD for Bans, Achievements, Badges, Questions, Game Configuration, Notifications,
  Announcements, Tournaments, Tickets, Analytics, Audit Logs (all currently placeholder routes)
- Career Route / Transfer Chain playable implementation
- Season system

## Requires an external provider decision

- Backend/database (auth, profile, realtime, everything currently mocked)
- Football data provider (Opta / API-Football / Sportmonks / other) — see `docs/football-data.md`
- Push notification provider (FCM or platform-native)
- Analytics provider (Firebase Analytics / Amplitude / PostHog / other)
- Error tracking provider (Sentry / Crashlytics / other)
- Realtime transport (Supabase Realtime / Firebase / raw WebSocket / other)

## Requires a legal/licensing decision

- Know the Value and Market Turbulence games: need a licensed player market-value data source
- Any real player photo or club crest: needs licensed image rights (current placeholders are
  generated, not fetched)
- Minimum age policy for registration — see `docs/unresolved-decisions.md`
- Final rating algorithm (Elo vs. Glicko-2 vs. other) — see `docs/unresolved-decisions.md`
