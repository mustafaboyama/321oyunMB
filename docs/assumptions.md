# Assumptions

Every conservative assumption made while building this foundation, in the order they arose.
Where a decision affects architecture broadly, the fuller rationale lives in `docs/architecture.md`
and is only summarized here.

## Architecture

- **Domain packages (`*_domain`, `football_data`, `game_engine`) are pure Dart**, containing only
  `domain/` + `data/` — no `presentation/` folder, no Flutter dependency, no Riverpod dependency.
  Presentation lives in the consuming app. See `docs/architecture.md` §2 for the full rationale.
- **`game_engine` depends on `football_data`**, and **`realtime_domain` depends on `game_engine`**
  — the two documented exceptions to "domain packages depend only on `shared_models`."
- **No code generation** (`build_runner`, `freezed`, `riverpod_generator`) — the CI command list
  the spec requires has no codegen step; adding one would silently make it incomplete.
- **Riverpod without codegen**, plain `Provider`/`NotifierProvider`/`AsyncNotifierProvider`.
- **Localization via Flutter's built-in `flutter gen-l10n`**, not a third-party codegen package.
- **No real OAuth SDKs added** (`google_sign_in`, `sign_in_with_apple` are not dependencies) —
  Google/Apple buttons call the same `AuthRepository` interface; the mock simulates success.
- **No fetched image assets anywhere** — avatars and team crests are generated in-code
  (initials/deterministic color) to avoid any licensing risk.
- **The admin app (`apps/admin_app`) is English-only**, hardcoded strings, no ARB files — it is an
  internal operations tool, not a guest-facing product surface, and localizing an internal tool
  was judged lower priority than the localization infrastructure for the actual product. Flagged
  in `docs/roadmap.md` as a possible future addition if the team grows internationally.
- **`packages/analytics_domain` is a thin re-export of `packages/app_core`'s analytics types**,
  not a separate implementation — analytics is cross-cutting infrastructure, not an independent
  feature domain, and app_core already owns `EnvConfig`/error-mapping/logging in the same spirit.

## Auth & onboarding

- **Session persistence key/format is a private implementation detail of `MockAuthRepository`** —
  not part of the `AuthRepository` interface, so a real adapter can use any format (JWT, cookie,
  etc.) without touching calling code.
- **Two additional `OnboardingRepository` methods were added beyond the spec's explicit list**:
  `hasCompletedProfileAfterSocialSignIn`/`markProfileCompletedAfterSocialSignIn` and
  `hasSeenInterestsPrompt`/`markInterestsPromptSeen`. The spec's `AuthSession.requiresProfileCompletion`
  flag has no clean way to flip back to `false` without re-triggering a sign-in in the mock, and
  interests needed the same "have we shown this optional step yet" tracking favorite-team already
  has. Both follow the exact pattern of the existing `hasSeenFavoriteTeamPrompt`.
- **Password minimum length is 8 characters** — not specified in the brief; a conservative common
  default.
- **Registration's country field defaults from `PlatformDispatcher.instance.locale.countryCode`**
  (coarse device region, not precise location), matching spec §14's "detect from device region."
- **A fixed 20-country reference list** (`apps/game_app/lib/features/auth/presentation/widgets/country_catalog.dart`)
  backs the registration country picker — not a full ISO-3166 list, to keep the initial build
  scoped; easy to extend.

## Profile & football data

- **`Profile.avatarUrl` exists but nothing sets it** — the avatar upload pipeline is deferred to a
  future `media_domain` package (spec explicitly separates storage-provider adapters from domain
  logic; no media provider has been selected).
- **All football seed data (players, teams, competitions) is fictional** — invented names, no real
  club identities — specifically to make it obvious the data is a placeholder, and to avoid any
  risk of scraping or misrepresenting real player facts without a licensed source.
- **Seed data is duplicated as both loose `.json` files (`packages/football_data/seed/`) and an
  embedded Dart string copy** (`lib/src/data/seed_data.dart`) — a pure-Dart package can't reliably
  read arbitrary files at runtime on every target (no filesystem on Flutter web), so the embedded
  copy is what actually runs; the loose files exist for human/tooling readability and must be kept
  in sync by hand until a generation script exists (tracked in the roadmap).

## Games

- **One-Club Players' "correct" answer is derived from career data heuristics** (senior, non-loan,
  non-national-team, non-youth team count; career span in years) rather than a separately-modeled
  fact, since the mock data doesn't have a dedicated "is one-club player" flag.
- **Career Breakpoint's tolerance-based scoring uses a 50%-relative-error cutoff** for zero points
  — not specified in the brief; a reasonable default for a "how close were you" mini-game.
- **Realtime mock's simplified answer contract is `isCorrect: bool`**, not the raw per-game answer
  value — keeps `realtime_domain` independent of any specific game's answer type. A real backend
  would need the raw answer for audit/replay; noted in `docs/game-rules.md`.

## Test accounts

- **Test account emails use a `@mock.local`-style domain** (never a real email provider) — spec
  §33 requires no real personal data.

## Admin app

- **Admin roles are chosen from a dropdown at mock login**, not looked up from a real user
  record — there is no admin user database yet.
