# Data Import (foundation only)

No real football data provider is integrated yet (see `docs/unresolved-decisions.md`). This
directory is a placeholder for the future import pipeline that will populate `football_data`'s
seed data from a licensed source.

Intended flow once a provider is selected:

1. Fetch from the provider's API (never scrape a website — spec §25 explicitly forbids this).
2. Map provider records to `football_data`'s entities (`FootballPlayer`, `FootballTeam`,
   `PlayerCareerEntry`, `PlayerStatistics`, `FootballCompetition`, `FootballSeason`), assigning a
   stable internal ID and recording the provider's ID in `ExternalSourceMapping`.
3. Set `SourceMetadata.verificationStatus` based on the provider's own confidence signals, if any.
4. Write versioned JSON output, bumping `SourceMetadata.dataVersion`.
5. Regenerate `packages/football_data/lib/src/data/seed_data.dart`'s embedded copies from the
   output (currently a manual step — see that file's doc comment).

No script exists yet because there is nothing to fetch from until a provider is selected.
