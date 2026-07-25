# 3 2 1! (Üçikibir!)

A football trivia and mini-game platform for iOS, Android, and web. This repository is a
production-oriented **modular foundation** — a Melos monorepo with strict repository-pattern
boundaries so the (not-yet-selected) backend, football-data provider, and every advanced feature
can be plugged in later without rewriting the app.

**Current state:** onboarding, guest mode, authentication (mock), home, profile, and 3 playable
mini-games are fully implemented against mock/in-memory repositories. Everything else (friends,
clans, tournaments, realtime multiplayer, push notifications, real football data, payments) is
scaffolded — domain models and repository contracts exist, with no UI or real backend behind them
yet. See `docs/roadmap.md` for the exact split, and never assume something is production-ready
just because a route exists — check whether it renders a `ComingSoonPlaceholder`.

## Repository structure

```
apps/
  game_app/         The player-facing Flutter app (iOS, Android, web)
  admin_app/         Internal operations/moderation web shell
packages/
  shared_models/      Result/Failure/Id/Locale/CountryCode types — pure Dart, depended on by everything
  app_core/           EnvConfig, AnalyticsService + adapters, error mapper, logger — pure Dart
  design_system/      Tokens, theme, shared widgets — Flutter
  localization/       ARB files + generated AppLocalizations — Flutter
  auth_domain/        AuthRepository contract + MockAuthRepository, username/age policies
  onboarding_domain/  Language/favorite-team/interests/tutorial progress tracking
  profile_domain/     Profile entity + MockProfileRepository
  football_data/      FootballDataRepository contract + fictional mock seed data
  game_engine/        Scoring primitives + the 3 playable games' question generators
  realtime_domain/    RealtimeGameRepository contract + local two-bot-player mock
  social_domain/, leaderboard_domain/, achievement_domain/, clan_domain/,
  tournament_domain/, notification_domain/, moderation_domain/,
  analytics_domain/   Scaffolded-only: contracts + mocks, no UI yet (see each package's README)
backend_contracts/     Draft OpenAPI/JSON-Schema/event contracts for a future backend
tools/                 Dev-only seed data + data-import foundation + local check scripts
docs/                  Architecture, flows, and decision records — see below
```

Every package's dependency direction and the reasoning behind it is documented in
`docs/architecture.md`.

## Setup

1. Install [FVM](https://fvm.app/): `brew install fvm`
2. From the repo root: `fvm use` (reads `.fvmrc`, installs Flutter 3.44.6 if needed)
3. Install [Melos](https://melos.invertase.dev/): `fvm dart pub global activate melos`
4. `fvm flutter pub get` from the repo root (resolves the whole workspace at once — this is a
   native Dart pub workspace, not just a Melos convention)
5. Android builds additionally need the Android SDK (platform 36, build-tools 36.0.0) configured
   via `fvm flutter config --android-sdk <path>`
6. iOS builds need Xcode with a configured signing team

## Development commands

Run from the repo root unless noted:

```bash
fvm dart format .                          # format everything
fvm flutter analyze                        # static analysis, whole workspace
(cd apps/game_app && fvm flutter test)     # Flutter-package tests — must run from that package's
(cd apps/admin_app && fvm flutter test)    # own directory; `flutter test` does not span the
(cd packages/design_system && fvm flutter test)  # workspace the way `flutter analyze`/`pub get` do.
(cd packages/<name> && fvm dart test)      # pure-Dart package tests (shared_models, app_core, auth_domain, ...)
./tools/scripts/check.sh                   # runs everything CI runs, locally, across every package
```

## Running the apps

```bash
cd apps/game_app
fvm flutter run -d chrome     # or -d <device-id> for iOS/Android
fvm flutter build web --release
fvm flutter build apk --debug
fvm flutter build ios --simulator   # requires Xcode

cd apps/admin_app
fvm flutter run -d chrome     # web-only app
```

## Environment configuration

Copy `.env.example` to `.env` for local tooling reference — **the apps themselves read
configuration from `--dart-define`, not from `.env`**, since release builds can't read a file at
runtime (see `docs/architecture.md` §9). No file in this repo contains a real credential.

## Mock data

Nothing in this build talks to a real backend. Every repository interface has exactly one
implementation today — a `Mock*` class, explicitly labeled development-only in its doc comment.
Football players/teams are fictional (see `docs/football-data.md`); profile statistics are fixed
mock numbers (see `docs/profile.md`); the admin app's mock login accepts any username with a
role picked from a dropdown.

## Current limitations

- No real backend, no real persistence beyond `shared_preferences`-backed session/onboarding state
- No real Google/Apple OAuth (buttons call the mock repository)
- No real football data, no real player photos or club crests
- No realtime multiplayer network transport (local two-player simulation only)
- No push notifications, no payments
- See `docs/roadmap.md` and `docs/unresolved-decisions.md` for the complete picture

## Documentation

- `docs/architecture.md` — module boundaries, dependency direction, why domain packages are pure Dart
- `docs/app-flow.md` — Mermaid diagrams for guest/registration/social/returning-user/tutorial/auth-gate flows
- `docs/authentication.md`, `docs/profile.md`, `docs/football-data.md`, `docs/game-rules.md`
- `docs/analytics-events.md`, `docs/security.md`, `docs/testing.md`
- `docs/roadmap.md`, `docs/assumptions.md`, `docs/unresolved-decisions.md`
