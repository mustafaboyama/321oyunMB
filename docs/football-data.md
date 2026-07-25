# Football Data

## Status

**No licensed provider selected.** `packages/football_data` defines `FootballDataRepository`
exactly per spec §25, plus `MockFootballDataProvider`, which merges two seed pools at
construction:

1. A small **fictional** pool (`packages/football_data/lib/src/data/seed/fictional_seed_data.dart`
   — invented names like "Riverside United"/"Kaan Yıldız") — this is the *only* pool with
   `PlayerStatistics` (appearances/goals/assists), so `career_breakpoint` (the one game that needs
   stats) only ever draws from it.
2. A much larger **real** pool (`.../seed/real_players_seed_data.dart`,
   `real_teams_seed_data.dart`, `real_careers_seed_data.dart` — 2,444 players, 25 clubs, ~3,000
   career stints), sourced from **Wikidata** (a CC0-licensed, freely reusable public database — not
   scraped from a proprietary provider) via a one-off transform script,
   `tools/data_import/bin/import_wikidata_seed.dart`. Every real entity carries
   `verificationStatus: unverified` and a `confidenceNote`, plus a `wikidata` `ExternalSourceMapping`
   pointing back to its source Wikidata item.

Both pools are still **not a licensed production data source** — see "What's still missing" below.

## Why the fictional pool still exists, and why it's no longer the whole story

The original rationale still applies to what real data *doesn't* cover: even widely known facts
sourced without a licensed feed risk embedding stale/wrong data that looks authoritative, and the
spec explicitly forbids scraping. Wikidata is different from an ad-hoc scrape — it's a structured,
openly licensed (CC0) database explicitly designed for reuse — so importing its player/club/career
*text* data is not the "unlicensed scraping" scenario the original fictional-only decision was
guarding against. What real data still can't responsibly provide, and what the fictional pool
still exists for:

- **Player statistics** (appearances/goals/assists) — no equivalent field exists in the Wikidata
  export used here, so `career_breakpoint` keeps using the 8 fictional stats-bearing players.
- **A obviously-fake fallback for tests/demos** that don't want real names in output.

## What's still missing (unchanged from before)

- **Crests/photos**: not imported, and not planned from Wikidata either — `design_system`'s
  `TeamCrestPlaceholder` (colored shape + initials, no real crest) remains the only club-visual
  treatment, per spec §25/§43's anti-unlicensed-logo-risk policy. The reference "3 2 1!" web
  project this real data was ported from does bundle real crest SVGs; those were deliberately
  **not** copied here.
- **Market value** (Know the Value, Market Turbulence): no equivalent in Wikidata; both games
  remain contract-only.
- **A verified/production feed**: `verificationStatus` stays `unverified` for every real entity —
  Wikidata is community-edited and not continuously fact-checked against an authoritative source,
  so career end-dates in particular may be stale or wrong. This import is dev-appropriate, not a
  substitute for a licensed provider before a real launch.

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

`tools/data_import/bin/import_wikidata_seed.dart` is a real, one-off (not CI, not portable) script
— see its header comment. It reads a fixed local path to a separate reference project's exported
Wikidata JSON, maps it to this package's schema (including a hand-built, verified-against-actual-data
country-name → ISO alpha-2 lookup table), and writes the three `real_*_seed_data.dart` files
directly. It is *not* meant to be re-run routinely — re-running it would need that reference
project's export to still exist at the same local path. The intended flow for an eventual
*licensed* provider (fetch from an API — never scrape — map to `FootballDataRepository` models,
assign `ExternalSourceMapping`, write versioned JSON, bump `dataVersion`) is unchanged and still
not implemented; this script only ever set `verificationStatus: unverified`.
