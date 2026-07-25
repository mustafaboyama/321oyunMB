# Architecture

## 1. Workspace shape

This is a **Melos-managed Dart/Flutter monorepo**, not a single app. Two deployable Flutter apps
(`apps/game_app`, `apps/admin_app`) consume a set of independent packages under `packages/`.
No app depends on another app. No package depends on an app. Dependencies only ever point
"inward" (apps → packages, never the reverse), and packages only depend on other packages that
are lower in the stack (see §3).

```
apps/game_app, apps/admin_app
        │  (path dependencies)
        ▼
packages/*_domain, football_data, game_engine   (feature/domain packages)
        │
        ▼
packages/design_system, packages/localization    (Flutter-dependent shared UI/i18n)
        │
        ▼
packages/app_core, packages/shared_models        (pure Dart shared kernel)
```

## 2. Deviation from the literal `domain/data/presentation` template — and why

The product spec's per-feature template is:

```
feature_name/
├── domain/
├── data/
└── presentation/
```

This repo implements every `packages/*_domain` package (plus `football_data`, `game_engine`,
`shared_models`) as **`domain/` + `data/` only — no `presentation/` folder inside the package**.
Presentation (Riverpod controllers/providers, screens, widgets) lives in the consuming app under
`apps/game_app/lib/features/<feature>/presentation/` or `apps/admin_app/lib/features/<feature>/presentation/`.

Reasons:

1. **Testability.** A pure-Dart package's `dart test` runs in milliseconds with no Flutter test
   harness. Every domain/data class in this repo is unit-testable without `flutter test`.
2. **Reuse beyond Flutter.** The same `AuthRepository`, `GameEngine`, or `RatingStrategy`
   interfaces can be reused from a future server-side Dart process, a CLI seed/import tool, or a
   second Flutter app — none of that is possible if the package pulls in Flutter.
3. **No version coupling.** Domain packages don't import `flutter_riverpod`, so they aren't
   forced to move in lockstep with the app's Riverpod/Flutter SDK version.
4. **The spec's actual rules are preserved.** "Domain layer must not import Flutter", "UI must
   not call APIs directly", "provider-specific code must live in adapters" — all still hold. This
   is a stricter reading of those rules, not a relaxation of them.

This is the one structural place this implementation diverges from the literal spec template,
and it is called out explicitly here as instructed by the spec itself ("If a simpler structure is
more appropriate for the existing repository, preserve the same modular boundaries and explain
the decision in `docs/architecture.md`").

`packages/daily_game_domain` (Günün Oyunu — see `docs/daily-game.md`) is the newest package
following this same shape: `domain/` (rotation formula, Istanbul calendar helpers, entities,
repository interface) + `data/` (`MockDailyGameRepository`), consumed by both apps' presentation
layers, with no `presentation/` folder of its own.

## 3. Dependency direction rules

- `shared_models` and `app_core` depend on nothing else in this repo (only pub.dev packages).
- `design_system` and `localization` depend only on `shared_models`/`app_core` (plus Flutter SDK).
- Every `*_domain` package, `football_data`, and `game_engine` depend only on `shared_models`
  (never on `design_system`, `localization`, or each other), with two documented exceptions:
  - `game_engine` depends on `football_data` — the three playable game modes generate their
    questions from football data, and there is no value in re-abstracting that behind a second
    interface when `FootballDataRepository` already is one.
  - `realtime_domain` depends on `game_engine` so its local two-player-simulating mock can reuse
    `game_engine`'s scoring/question primitives instead of re-implementing them.
  No other package depends on `realtime_domain`, and nothing depends on `game_engine` except
  `realtime_domain` and the apps.
- `apps/game_app` and `apps/admin_app` are the only places that import `flutter_riverpod`,
  `go_router`, and every domain package's mock implementation. **Provider wiring in the app is
  the single composition root** — it is the only place a concrete repository implementation
  (currently always a `Mock*` class) is constructed and handed to the rest of the app through an
  abstract interface.

## 4. Repository pattern & provider adapters

Every capability that will eventually talk to a real backend, football-data API, or push
provider is defined as an abstract interface in a `domain/repositories/` folder (e.g.
`AuthRepository`, `ProfileRepository`, `FootballDataRepository`, `RealtimeGameRepository`,
`AnalyticsService`). Today, exactly one implementation of each exists: a `Mock*` class in the
package's `data/` folder, clearly named and documented as development-only. When a real backend
is selected, a new adapter class (e.g. `SupabaseAuthRepository`) implements the same interface in
a new `data/` source file — **no domain code, no presentation code, and no other package should
need to change.**

## 5. State management

`flutter_riverpod` (provider/notifier style, **no code generation** — see §8). Every screen's
async state is one of `AsyncLoading` / `AsyncData` / `AsyncError`, mapped in the UI to the design
system's loading/empty/error state widgets. Empty state is modeled explicitly (e.g.
`AsyncData(EmptyList())`) rather than conflated with loading or error.

## 6. Navigation

`go_router` in each app, one `GoRouter` instance per app (not shared — the two apps have
completely different route trees and auth models). Route guards read a small set of Riverpod
providers (`authSessionProvider` for `game_app`, `adminSessionProvider` for `admin_app`) via
`redirect`. Every scaffolded-only feature (clans, tournaments, friends, etc.) has a real route
that renders `ComingSoonPlaceholder` from `design_system` — the route exists and is reachable
from navigation, but the screen behind it is explicitly labeled as a preview.

## 7. Responsive layout

One shared `ResponsivePageContainer` + breakpoint set (`design_system/lib/src/layout`) drives
three navigation shells (`BottomNavShell` on mobile widths, `NavigationRailShell` on tablet,
`SidebarShell` on desktop web) that all read the **same** navigation-destination list and the
**same** Riverpod providers — there is exactly one business-logic path per screen; only the
chrome around it changes by `LayoutSize`.

## 8. Why no code generation (`build_runner`, `freezed`, `riverpod_generator`)

The CI pipeline required by the spec is exactly: `pub get`, `dart format`, `flutter analyze`,
`flutter test`, `flutter build web`, `flutter build apk --debug`. There is no `build_runner`
step. Introducing `freezed`/`json_serializable`/`riverpod_generator` would silently make that CI
list incomplete (stale generated files would pass `analyze` but be wrong). Instead:

- Immutable models are hand-written with `copyWith`, `==`/`hashCode` via `equatable`.
- Riverpod providers use the non-generated `Provider`/`NotifierProvider`/`FutureProvider` APIs.
- Localization uses Flutter's **built-in** `flutter gen-l10n`, which runs automatically as part
  of `flutter pub get`/build — not a separate generator dependency.

This can be revisited later (tracked in `docs/roadmap.md`) once the team has a CI step for it.

## 9. Environment separation

`packages/app_core` defines a typed `EnvConfig` (`development` / `staging` / `production`) read
from `--dart-define` values at build time (not from `.env` — Flutter web/mobile release builds
cannot read a `.env` file at runtime; `.env` is for local tooling scripts only, e.g. `tools/`).
Each app has a small `lib/bootstrap/env_*.dart` per environment that supplies `--dart-define`
defaults for local `flutter run`. Startup validation (`EnvConfig.validate()`) fails fast with a
readable error if a required key is missing in a non-development environment, rather than
silently sending requests to an empty URL.

## 10. Testing strategy

See `docs/testing.md` for the full manual matrix. In short: every domain/data class gets `dart
test` unit tests colocated by package; every screen/flow gets a `flutter test` widget test in the
owning app; one `integration_test` in `apps/game_app` drives the guest→register→tutorial→home
path end-to-end against the mock repositories.
