# clan_domain

**Status: scaffolded only.** `Clan`, `ClanMember`, invitations, join requests, and clan activity
models exist. Default max member count is 10 and is configurable via `ClanConfig` (spec §22).
`ClanScoringStrategy` is a real interface — `AverageRatingClanScoringStrategy` is a reference
implementation only, **not** the final scoring algorithm (which is an unresolved product
decision, see `docs/unresolved-decisions.md`); it deliberately is not a simple ELO sum, per spec.

`MockClanRepository` is in-memory, development-only. Clan matches, clan leaderboards (see
`leaderboard_domain`), and clan moderation are not wired up yet.
