# Profile

## Status

Fully implemented UI + domain contracts, **mock statistics**. `packages/profile_domain` defines
the `Profile` entity and `ProfileRepository`; `MockProfileRepository` seeds one profile per mock
auth session and lets the app edit display name, favorite team, language, and avatar for real (in
memory, lost on reinstall — there is no backend to persist to). Ranked/Tournament Elo are shown on
the profile screen but deliberately do **not** live on `Profile` — see "Ranked/Tournament Elo" below.

## `Profile` entity fields

Mirrors spec §20 exactly: avatarUrl (`null`, `'preset:<id>'`, or a `data:` URL — see "Avatar /
media" below), displayName, username, playerId (public 10-digit), favoriteTeamId (nullable),
countryCode, preferredLocale, createdAt, totalPlayTimeSeconds, totalMatches, totalChallenges,
wins, losses, draws, totalPoints, winRate/lossRate (both derived, not stored, both zero-guarded at
0 matches), generalRating, perGameRatings (map), seasonRatings (placeholder empty list — season
system not built), tournamentRatings (placeholder empty list), achievements (placeholder empty
list), badges (placeholder empty list), badgeShowcase (placeholder empty list — **not** the real
badge-showcase source of truth; see "Badges" below), friendsCount (placeholder 0), clan
(placeholder null), matchHistory (placeholder empty list), recentActivity (placeholder empty
list), emailVerified (bool, read from the auth session, not duplicated as separate state).

Fields still marked "placeholder" above are real, typed fields with real (empty) values — not
commented-out or `TODO` code — and the profile screen labels the sections built on them as
**"Preview" / "Coming soon"** rather than rendering fabricated numbers.

## What is editable today

- Display name (validated: 1–40 chars, no leading/trailing whitespace).
- Avatar — an uploaded photo or one of the app's own preset icons (see "Avatar / media" below).
- Favorite team (from `MockFootballDataProvider`'s team list; nullable, can be cleared).
- Preferred language (writes through `onboarding_domain`'s locale persistence AND the profile's
  `preferredLocale` field, per spec §8.7 "synchronize the preferred language with the user
  profile through the repository abstraction").

Username is **not** editable from this first implementation's profile screen even though the
domain layer supports the 30-day-cooldown change policy — wiring that control up is listed in
`docs/roadmap.md` (month-one MVP), since it needs a confirmation/cooldown UI this pass didn't
build.

## Avatar / media

`ProfileRepository.updateAvatar({userId, source: AvatarSource})` is real, where `AvatarSource` is
either `UploadedPhotoAvatarSource(bytes, mimeType)` or `PresetAvatarSource(presetId)` — both
defined in `profile_domain` (no separate `media_domain` package exists; the validation/entity
logic here is small enough that adding one would have been premature). `validateAvatarSource`
(same file) enforces JPEG/PNG only and a 500 KB cap, called twice by design: once in the picker UI
for instant feedback, and again inside `MockProfileRepository.updateAvatar` (the real enforcement
point — client-side checks are only ever a courtesy). `image_picker`'s `maxWidth`/`maxHeight`/
`imageQuality` params do the client-side downscale/compression; there is no separate
`image_cropper` dependency — the picker sheet shows a live circular preview instead of true
pixel-cropping.

**Storage is a mock-appropriate shortcut, not production-scale**: `MockProfileRepository` base64-
encodes an uploaded photo directly into `Profile.avatarUrl` as an inline `data:` URL through the
same `KeyValueStore` every other mocked resource uses — never a real uploaded file at a generated
object key. `avatar_validation.dart`'s `safeAvatarFilename` computes what that object key *would*
be (sanitized user id + timestamp + correct extension) so the real-upload code path is designed
even though nothing calls it yet; a real backend would upload to object storage and store a CDN
URL here instead. Preset avatars (`design_system`'s `avatarPresets` — 8 Material-icon-and-color
pairs, never a real club crest/logo, which this app has no license for) store as `'preset:<id>'`.
`design_system`'s `Avatar` widget renders all three cases (uploaded photo, preset, or the
seeded-initials fallback for neither/a corrupted image) from one `avatarUrl` string.

## Badges

Two badge concepts exist, deliberately not merged: `Profile.badges`/`badgeShowcase` (a "placeholder
empty list" field pair, never wired to anything) and `achievement_domain`'s `Badge`/`BadgeAward`/
`getBadgeShowcase`/`setBadgeShowcase` — **the real, actually-used source of truth**. The showcase is
`List<String?>`, always exactly 6 entries (`null` = empty slot) — a fixed-position array, not a
compact "just the filled ones" list, so clearing one slot never shifts the others into a different
position. `MockAchievementRepository` seeds every user with the same 3-of-6 badges "earned"
(deterministic mock data, matching `MockProfileRepository.ensureProfile`'s convention) so the
showcase UI (`BadgeShowcase`, in `game_app`) has real earned badges to demonstrate. `BadgeShowcase`
wraps the profile header: 3 slots flank it left/right on a wide viewport, or stack as a 3+3 grid
below it on a narrow one (spec: "Küçük ekranlarda profilin iki yanında yer kalmazsa rozetleri
profil kartının altında 3+3 düzeninde göster").

## Ranked/Tournament Elo

Deliberately **not** `Profile` fields — they live in `leaderboard_domain`'s
`MatchSettlementRepository`, ledger-derived the same way tickets/energy are, so this profile can
never hold two drifting copies of a value another package already owns (see
`docs/matches-and-rating.md`). The profile screen's stats section combines them for display via
`rankedEloProvider`/`tournamentEloProvider` (`app/providers/rating_providers.dart`).

## Player ID visibility

The public 10-digit `playerId` is shown on the profile screen (per spec example: "Player ID:
5831047296"). The internal UUID (`Profile.internalId`) is never rendered in any widget — grep
`apps/game_app/lib` for `internalId` in a widget file should always return nothing.
