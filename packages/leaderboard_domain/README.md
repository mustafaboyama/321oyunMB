# leaderboard_domain

**Status: scaffolded only.** `LeaderboardRepository` returns a fixed set of mock entries
regardless of scope/query. `RatingStrategy` is a real, swappable interface — `SimpleEloRatingStrategy`
is provided only as an exercisable reference implementation, **not** an endorsed production
rating system. Which algorithm (Elo, Glicko-2, TrueSkill, or something else) ships is an
unresolved product decision — see `docs/unresolved-decisions.md`.

Ranked results must eventually be computed server-side only — see `docs/security.md`. This
package never computes or persists a "real" rating change from a real match; that logic belongs
to a future backend.
