# CLAUDE.md

Instructions for any AI agent (or human) working in this repository. Read `docs/architecture.md`
first for the full reasoning; this file is the enforceable rule summary.

## Architecture rules

- **Domain packages (`packages/*_domain`, `football_data`, `game_engine`) are pure Dart.** No
  `package:flutter` import anywhere under a `domain/` or `data/` folder. If a screen needs Flutter
  widgets around domain logic, that code belongs in the consuming app's `presentation/` layer, not
  in the package.
- **Dependency direction is one-way**: apps depend on packages; packages never depend on an app.
  Within packages, only two documented exceptions exist (`game_engine` → `football_data`,
  `realtime_domain` → `game_engine`) — see `docs/architecture.md` §3 before adding a new
  cross-package dependency.
- **Every provider-facing capability is behind an interface** (`AuthRepository`,
  `FootballDataRepository`, `RealtimeGameRepository`, ...). The only implementation today is a
  `Mock*` class. Never hardcode a real provider's SDK call into domain or presentation code — add
  a new adapter class implementing the existing interface instead.
- **No code generation.** No `build_runner`, `freezed`, `json_serializable`, or
  `riverpod_generator` dependency. Models are hand-written immutable classes; Riverpod providers
  use the non-generated API. This keeps the CI command list (see below) complete and correct —
  don't add a codegen step without updating CI and this file together.
- **State management is Riverpod**, composition-rooted in each app's `lib/app/providers/` —
  that's the only place a `Mock*` repository is constructed. Screens and controllers depend on the
  abstract interface type, never the concrete mock class.
- **Navigation is go_router**, one instance per app. Every scaffolded-only feature has a real,
  reachable route rendering `ComingSoonPlaceholder` (or `ModulePlaceholderScreen` in admin_app) —
  never a blank screen and never fabricated data standing in for a real feature.

## File ownership rules

- Don't add a new top-level package without updating `pubspec.yaml`'s `workspace:` list, this
  file's architecture section if the dependency rules change, and `docs/architecture.md`.
- Don't modify a `Mock*` repository's public interface without updating the corresponding
  `docs/*.md` file that documents it and the tests that exercise it.
- Localized strings live only in `packages/localization/lib/l10n/arb/*.arb`. Do not hardcode
  user-visible text in `apps/game_app` widgets (the admin app is an exception — see
  `docs/assumptions.md` for why).

## Testing requirements

- Every new domain/data class needs a colocated unit test (`dart test` for pure-Dart packages,
  `flutter test` for Flutter packages).
- Every new screen needs at minimum a smoke widget test confirming it renders without throwing.
- Don't skip, comment out, or weaken a test to make a build pass. Fix the underlying issue, or if
  the test's premise was wrong, replace it with a correct one and say so in the commit message.
- **Run the app, don't just run the analyzer.** `flutter analyze`/`flutter test` passing does not
  mean a UI change works — two real, non-trivial bugs in this codebase's history (a Riverpod
  provider that never re-notified after a same-value update, causing a permanent redirect loop;
  a button theme with `Size.fromHeight` giving every button infinite width, breaking any `Row`
  layout) were invisible to `flutter analyze` and only surfaced by actually launching the built
  web app in a browser and clicking through the flow. Before calling a UI change done, build it
  and drive it — see `docs/testing.md`.

## Git rules

- Do not modify unrelated files in a commit/PR.
- Do not amend or force-push shared history.
- Never commit `.env`, only `.env.example`.

## Security rules

- **Never expose secrets.** No API key, token, or credential in source, `--dart-define` defaults,
  or CI config — see `docs/security.md`.
- **Never trust the client for ranked outcomes.** Rating changes, win/loss records, ticket
  balances, and tournament progression must be server-authoritative once a real backend exists —
  see `docs/security.md`.
- **Never introduce provider lock-in.** A backend/football-data/push/analytics provider choice
  must go behind the existing interface for that capability, implemented as a new adapter class.
- Admin panel permission checks (`moderation_domain`'s `AdminPermissions`) are a UI convenience
  only, never a substitute for server-side authorization.

## Required commands (must all pass before calling work done)

```bash
fvm dart format --output=none --set-exit-if-changed .
fvm flutter analyze
fvm flutter test                 # per Flutter package (game_app, admin_app, design_system, localization)
(cd packages/<name> && fvm dart test)   # per pure-Dart package
fvm flutter build web --release
fvm flutter build apk --debug
```

If a command can't run because a dependency is missing (no Xcode, no Android SDK, no Chrome),
say so explicitly — never report it as passing.

## Definition of done

A feature is done when: the modular structure is respected, mock implementations are clearly
labeled development-only, real tests exist and pass, the app has actually been run (not just
analyzed) to confirm the change works, documentation is updated, and no placeholder is presented
as a finished feature.
