# Football Data

## Status

**No licensed provider selected.** `packages/football_data` defines `FootballDataRepository`
exactly per spec §25, plus `MockFootballDataProvider`, which reads from local JSON seed files in
`packages/football_data/assets/seed/`. All team/player data in those files is **fictional
placeholder data** (invented names, no real crests, no real photos, no real market values) —
see `tools/seed_data/README.md` for the "why fictional, not real players" rationale (licensing).

## Why fictional data, not a small set of real public-domain facts

Even widely known facts (a player's real career history) sourced without a licensed feed risk
embedding stale/wrong data that looks authoritative, and the spec explicitly forbids scraping.
Using clearly fictional clubs/players ("Riverside United", "Kaan Yıldız") in the mock data makes
it obvious to every developer and reviewer that this is placeholder content, not a shortcut
production data source.

## Interfaces

`FootballDataRepository`: `getPlayers`, `getTeams`, `getPlayerCareer`, `getPlayerStatistics`,
`getCompetitions`, `getSeasons` — signatures match spec §25 verbatim.

Every entity carries an **internal ID** (stable, repo-generated) separate from an
`ExternalSourceMapping` list (`{providerName, externalId, lastUpdated, dataVersion}`), so a real
provider integration later attaches its own IDs without renaming anything internal ID-dependent
(favorite team selection, game engine references, profile's `favoriteTeamId`, etc. all point at
the internal ID).

Each entity also carries `verificationStatus` (`unverified | reviewed | verified`) and an
optional `confidenceNote` — fields that exist now specifically so a real data-import pipeline
(`tools/data_import/`) has somewhere to record its confidence without a schema migration later.

## Data import tooling

`tools/data_import/` contains only a **foundation**: a `SeedRecord` schema-compatible JSON shape
and a stub script documenting the intended flow (fetch from a provider → map to
`FootballDataRepository` models → write versioned JSON → bump `dataVersion`). It does not call
any real API today.

## Crests / images

No crest or player-photo assets are bundled. `design_system`'s `TeamCrestPlaceholder` renders a
colored shape + team initials, deterministically derived from the team's internal ID, everywhere
a crest would appear (team picker, Transfer Detective game, profile favorite team). This avoids
any unlicensed-logo risk entirely, per spec §25 and §43.
