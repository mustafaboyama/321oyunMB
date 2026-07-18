# Profile

## Status

Fully implemented UI + domain contracts, **mock statistics**. `packages/profile_domain` defines
the `Profile` entity and `ProfileRepository`; `MockProfileRepository` seeds one profile per mock
auth session and lets the app edit display name, favorite team, and language for real (in
memory, lost on reinstall — there is no backend to persist to).

## `Profile` entity fields

Mirrors spec §20 exactly: avatar (generated placeholder, not an upload — see below),
displayName, username, playerId (public 10-digit), favoriteTeamId (nullable), countryCode,
preferredLocale, createdAt, totalPlayTimeSeconds, totalMatches, totalChallenges, wins, losses,
draws, winRate (derived, not stored), generalRating, perGameRatings (map), seasonRatings
(placeholder empty list — season system not built), tournamentRatings (placeholder empty list),
achievements (placeholder empty list), badges (placeholder empty list), badgeShowcase (placeholder
empty list, max size configurable), friendsCount (placeholder 0), clan (placeholder null),
matchHistory (placeholder empty list), recentActivity (placeholder empty list),
emailVerified (bool, read from the auth session, not duplicated as separate state).

Fields explicitly marked "placeholder" above are real, typed fields with real (empty) values —
not commented-out or `TODO` code — and the profile screen labels the sections built on them as
**"Preview" / "Coming soon"** rather than rendering fabricated numbers.

## What is editable today

- Display name (validated: 1–40 chars, no leading/trailing whitespace).
- Favorite team (from `MockFootballDataProvider`'s team list; nullable, can be cleared).
- Preferred language (writes through `onboarding_domain`'s locale persistence AND the profile's
  `preferredLocale` field, per spec §8.7 "synchronize the preferred language with the user
  profile through the repository abstraction").

Username is **not** editable from this first implementation's profile screen even though the
domain layer supports the 30-day-cooldown change policy — wiring that control up is listed in
`docs/roadmap.md` (month-one MVP), since it needs a confirmation/cooldown UI this pass didn't
build.

## Avatar / media

`ProfileRepository` does not expose an "upload image" method yet — there is no `media_domain`
package. Avatars are rendered by `design_system`'s `Avatar` widget from initials + a deterministic
color, never a fetched image. Real upload will go through a future `media_domain` package with a
`MediaRepository` interface (storage-provider-agnostic, same pattern as everything else) —
tracked in `docs/roadmap.md`.

## Player ID visibility

The public 10-digit `playerId` is shown on the profile screen (per spec example: "Player ID:
5831047296"). The internal UUID (`Profile.internalId`) is never rendered in any widget — grep
`apps/game_app/lib` for `internalId` in a widget file should always return nothing.
