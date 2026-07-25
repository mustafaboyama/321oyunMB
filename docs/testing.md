# Testing

## Automated tests

- **Unit tests**: every domain/data class in `packages/*` has colocated `dart test` coverage
  (validators, mock repositories, scoring strategies, the player-ID generator, the tutorial state
  machine, etc.) — run per-package with `fvm dart test` (pure Dart packages) or
  `fvm flutter test` (Flutter packages: `design_system`, `localization`).
- **Widget tests**: `apps/game_app/test/` — see the list in the repo root's final report / commit
  history for exactly which screens are covered.
- **Integration test scaffold**: `apps/game_app/integration_test/` covers the guest → register →
  tutorial → home path.

Run everything from the repo root: `fvm flutter test` runs Flutter-package tests across the
workspace; each pure-Dart package additionally supports `cd packages/<name> && fvm dart test`.

## Why this document also exists: automated tests don't cover a real device/browser

`flutter analyze` and `flutter test` catch type errors and logic bugs in isolation — they do not
catch a button given infinite width breaking a `Row` layout, or a Riverpod provider whose cached
`AsyncValue` never re-notifies after a same-value update causing a screen to be permanently stuck.
Both of those were real bugs caught only by actually launching the built app in a browser and
clicking through it during this project's initial build (see the two `// caught via a real browser
run` comments in `apps/game_app/lib/app/router/app_router.dart` and
`apps/game_app/lib/features/onboarding/presentation/screens/language_popup_screen.dart`, and the
one in `packages/design_system/lib/src/theme/app_theme.dart`). Treat the manual checklist below as
required before any release, not optional.

## Manual test checklist

For each platform/condition, walk: language popup → Welcome → guest browsing → attempt to start a
game (auth gate) → register → tutorial (shown once) → home → profile (including the dismissible
email-verification reward card, if unverified) → change favorite team → settings → language
change.

### Platforms

- [ ] Chrome (web) — desktop width (sidebar nav) and a narrow/resized window (bottom nav)
- [ ] Android emulator
- [ ] Android physical device
- [ ] iOS Simulator
- [ ] iPhone physical device (requires a signing team configured locally — see README)

### Screen sizes

- [ ] Small phone width (~360–390px) — bottom navigation, no horizontal overflow anywhere
- [ ] Tablet width (~700–1000px) — navigation rail, `ResponsivePageContainer` caps content width
- [ ] Desktop/wide web (1280px+) — sidebar navigation

### Network conditions

- [ ] Slow network (Chrome DevTools throttling) — loading states appear, nothing hangs silently
- [ ] Fully offline — mock repositories still work (no network calls exist yet to fail); confirm
      no screen shows a raw exception

### Input

- [ ] Keyboard-only navigation on web (Tab/Shift+Tab/Enter through the registration form)

### Language

- [ ] Turkish — every fully-translated string renders correctly, no missing-key fallback text
- [ ] English — same
- [ ] A "coming soon" language (e.g. Spanish) is selectable in the picker but shown disabled with
      a "Coming soon" badge, and does not become the active app language

### Flows

- [ ] Guest mode: can browse Home/Games/Online/Leaderboard/Profile/Settings; attempting to start a
      game shows the `AuthGate` modal with Register/Sign in/Not now
- [ ] Registration: every validation error message appears for its field; marketing
      allow/deny both let registration succeed; successful registration lands on Home
- [ ] Login: both an email and a username work as the identifier; wrong password shows an error
- [ ] Tutorial: shown automatically exactly once right after registering, not on every app open or
      every game entry; Next/Back navigate correctly; Skip exits immediately; progress label
      matches the current step; the real screen named by each step's copy (Home, Games, Profile,
      Settings, or the matching Coming Soon screen) is visibly correct behind the step card, not a
      repeated generic image; replaying from Settings resets and shows step 1 again
- [ ] Profile: display name edit persists (until app restart — mock data is in-memory), favorite
      team and language edits route correctly; an unverified account shows the dismissible
      email-verification card with the resend button and reward text; dismissing hides it; the
      small Verified/Unverified badge next to the avatar still reflects status either way

## Admin app checklist

- [ ] Mock login accepts any username and a chosen role
- [ ] Sidebar shows only the modules the chosen role has permission for (verified: `readOnly`
      shows only Dashboard; `gameAdmin` shows Dashboard + Questions + Game Configuration +
      Leaderboards + Tournaments)
- [ ] Dashboard shows mock stat cards backed by real mock repository data (user count, open
      report count)
- [ ] Reports list renders seeded mock reports with status badges
- [ ] An unimplemented module route renders the "Preview" placeholder, never a blank screen or a
      crash
