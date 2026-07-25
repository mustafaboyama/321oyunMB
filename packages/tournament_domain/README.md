# tournament_domain

**Status: scaffolded only.** Tournament/round/entry/reward models exist. Tickets are modeled as a
**ledger** (`TicketTransaction`) rather than a single editable integer balance, per spec §29 —
balance is always derived by summing transactions. Default daily free tickets is 3 and is
configurable via `TicketEconomyConfig`.

`MockTournamentRepository` is in-memory, development-only, with one mock tournament. No payments
are implemented (spec explicitly defers this) — ticket purchases are not possible; only
`grantDailyFreeTickets` exists as a mock credit path.
