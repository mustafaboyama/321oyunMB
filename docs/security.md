# Security

This document states the rules this codebase follows today and the rules a future backend
integration **must** follow — read it before wiring up any real provider.

## No secrets in the repository

- `.env` is gitignored; only `.env.example` (placeholders, no real values) is committed.
- No API key, service-role key, or signing credential appears anywhere in source, `--dart-define`
  defaults, or CI config.
- `packages/app_core`'s `EnvConfig` is populated from `--dart-define` at build time, never read
  from a checked-in file at runtime (see `docs/architecture.md` §9).

## The client is never trusted for ranked outcomes

None of the following may ever be computed or written by the client once a real backend exists —
today's mocks compute them locally *only* because there is no backend yet, and every such
computation is documented as such:

- Rating changes (`leaderboard_domain`'s `RatingStrategy` — see its doc comment)
- Win/loss/draw records and match results (`game_engine`'s `GameResult` — see its doc comment)
- Ticket balances beyond the mock ledger (`tournament_domain`'s `TicketTransaction`)
- Tournament progression and rewards
- Clan scores (`clan_domain`'s `ClanScoringStrategy`)

The scoring *logic* itself (`packages/game_engine`'s `ScoringStrategy` implementations) is written
as pure functions of `(answer, expected, elapsed, timeLimit)` with no I/O and no client-only
state, specifically so a future server can run the identical class to validate or recompute a
submitted result — see `docs/game-rules.md`.

## Admin authorization is a UI convenience only

`moderation_domain`'s `AdminPermissions` (used by `apps/admin_app`'s route guards and sidebar
filtering) determines what the admin UI *shows*. It is **not** a security boundary. A production
system must check every admin action's permission server-side, independently of what the client
requested — hiding a button is not authorization. See the doc comment on `AdminPermissions.forRole`.

## No provider lock-in

Every capability that will eventually call a real backend, football-data API, push provider, or
payment processor is behind an abstract interface (`AuthRepository`, `FootballDataRepository`,
`RealtimeGameRepository`, `NotificationRepository`, ...) with exactly one implementation today: a
`Mock*` class, explicitly labeled development-only in its doc comment. Swapping a provider means
writing one new adapter class; no domain or presentation code should need to change. See
`docs/architecture.md` §4.

## Authentication specifics

- No real password hashing exists (there is no real backend to hash against).
- No real OAuth round trip for Google/Apple sign-in — see `docs/authentication.md`.
- Session tokens are not JWTs or anything cryptographically meaningful; the mock session is a
  plain JSON blob in local storage, appropriate only for development.
- `AuthRepository.signOutAllDevices()` is a stub identical to `signOut()` in the mock — real
  multi-device session revocation requires a backend.

## Analytics privacy

`AnalyticsEvent.validate()` throws if a forbidden key (`password`, `email`, `dateOfBirth`,
`authToken`, `accessToken`, `refreshToken`, `messageContent`, `passwordConfirmation`) appears in an
event's properties — enforced at runtime, not just by convention. See `docs/analytics-events.md`.

## Test accounts

The 4 seed accounts in `tools/seed_data/` (see its README) are marked `isTestAccount: true`, use
fake `@mock.local`-style emails, and must be excluded from any future production analytics export
or real leaderboard query. They are never created in a production build path — they only exist as
seed-script output for local development.

## Reporting a real vulnerability

This is a development-stage foundation with no production deployment. If you find a security
issue in this repository, open an issue describing it — there is no user data or production
system at risk yet.
