# Seed Data

## Test accounts (spec §33)

`test_accounts.json` lists 4 development-only accounts. Rules:

- **Never included in a production seed.** These credentials are documented here only for local
  development; there is no script that runs against a production database.
- **No real personal data.** Emails use a `@mock.local`-style domain that does not exist.
- **Marked as test accounts.** Every account created through `MockAuthRepository` has an
  `isTestAccount` field on `AuthUser` (`packages/auth_domain`); a real backend must persist and
  honor the same flag so these accounts are excluded from production analytics and real
  leaderboards (spec §33, `docs/security.md`).

None of these accounts currently exist in `MockAuthRepository` automatically — `apps/game_app`'s
mock repository starts empty and accounts are created by actually registering through the UI (or,
for the admin app, by picking a role at the mock login screen, which does not require a
pre-existing account at all). This file is documentation for developers to use consistently, not
an auto-seeding script — see `docs/roadmap.md` for a real seeding script as a future improvement.

## Football reference data

The football seed data consumed by `packages/football_data`'s `MockFootballDataProvider` lives in
that package: `packages/football_data/seed/*.json` (human-readable copies) and
`packages/football_data/lib/src/data/seed_data.dart` (the embedded copy actually loaded at
runtime — see that file's doc comment for why both exist). All of it is fictional placeholder data;
see `docs/football-data.md`.
