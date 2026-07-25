# Data Import

## `bin/import_wikidata_seed.dart` (real, already run once)

A one-off, non-CI, non-portable script that imported a separate reference project's
Wikidata-sourced player/club/career data into `packages/football_data`'s real seed pool — see
`docs/football-data.md` for what this does and doesn't resolve. It reads a fixed local path
(documented in the script header) and is not meant to be re-run routinely; re-running it
regenerates `packages/football_data/lib/src/data/seed/real_*_seed_data.dart` from scratch. Run it
with `dart run tools/data_import/bin/import_wikidata_seed.dart --list-nationalities` first if the
source data ever changes, to verify the country-name → ISO lookup table still covers every
distinct value before the real run.

## A licensed provider (still not integrated)

No *licensed* football data provider is integrated (see `docs/unresolved-decisions.md`) —
Wikidata is a freely-licensed public database, not a licensed sports-data feed, and doesn't cover
market value or statistics. Intended flow once a provider is selected:

1. Fetch from the provider's API (never scrape a website — spec §25 explicitly forbids this).
2. Map provider records to `football_data`'s entities (`FootballPlayer`, `FootballTeam`,
   `PlayerCareerEntry`, `PlayerStatistics`, `FootballCompetition`, `FootballSeason`), assigning a
   stable internal ID and recording the provider's ID in `ExternalSourceMapping`.
3. Set `SourceMetadata.verificationStatus` based on the provider's own confidence signals, if any.
4. Write versioned JSON output, bumping `SourceMetadata.dataVersion`.
5. Regenerate `packages/football_data/lib/src/data/seed_data.dart`'s embedded copies from the
   output (currently a manual step — see that file's doc comment).
