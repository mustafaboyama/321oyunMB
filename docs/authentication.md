# Authentication

## Status

**Scaffolded now, mock-backed.** `packages/auth_domain` defines the full contract; the only
implementation today is `MockAuthRepository`, which is explicitly development-only (see
`packages/auth_domain/lib/src/data/mock_auth_repository.dart` header comment). No real backend,
no real Google/Apple OAuth, no real password hashing or server-side session validation exists
yet. Do not deploy this to production users.

## Contract

`AuthRepository` (`packages/auth_domain/lib/src/domain/repositories/auth_repository.dart`)
exposes exactly the methods specified in the product brief: `observeSession`,
`registerWithEmail`, `signInWithIdentifier`, `signInWithGoogle`, `signInWithApple`,
`continueAsGuest`, `linkGoogleAccount`, `linkAppleAccount`, `resendVerificationEmail`,
`sendPasswordReset`, `signOut`, `signOutAllDevices`.

`signInWithIdentifier` accepts either an email or a username in the `identifier` field — the
repository/backend adapter is responsible for resolving which one it is server-side (the mock
resolves it by checking for `@`).

## Session model

`AuthSession` is a sealed union of `AuthSession.guest()`, `AuthSession.authenticated(user, ...)`,
and `AuthSession.unauthenticated()`, broadcast via `observeSession()` (`Stream<AuthSession>`).
UI never inspects a nullable "current user" — it always switches on the session type, so a guest
screen and an authenticated screen can never accidentally share state.

`MockAuthRepository` persists the session to `shared_preferences` under a namespaced key so a
guest's language and browsing state survive an app restart (spec §6/§7), and an authenticated
mock session survives restart without needing to re-login.

## Username rules (`UsernameValidator`)

3–20 chars, letters/numbers/period/underscore only, no leading/trailing period, no consecutive
periods, case-insensitive uniqueness (normalized to lowercase before comparison/storage),
displayed with a leading `@` in the UI. Reserved-username and inappropriate-content checks are
**not hardcoded into the validator** — they go through an injected `UsernameFilter` interface
(`packages/auth_domain/lib/src/domain/services/username_filter.dart`) so a real profanity/reserved
list can be swapped in later without touching validation logic. The mock filter only blocks an
explicit reserved list (`admin`, `moderator`, `support`, `üçikibir`, `321oyun`, etc.) — it is not
a production content-moderation system.

Username change cadence (30 days) is a configurable value on `UsernameChangePolicy`, not a
hardcoded constant.

## Player ID

`PlayerIdGenerator` produces a public 10-digit numeric ID, checked against a
`Set<String>`/repository-provided "already used" lookup with retry-on-collision. This is
explicitly a **development-only generator** — production ID issuance/uniqueness must be
backend-authoritative (see `docs/unresolved-decisions.md`). The internal user ID (a UUID) is
never derived from, or dependent on, the public player ID.

## Email verification

Verification does **not** gate access (spec §13). `EmailVerificationReminderBanner` in
`design_system` is dismissible; dismissal is persisted with a re-show cooldown
(`EmailVerificationReminderPolicy`, default 7 days) rather than showing on every app open once
dismissed once — this avoids the "infinite notification loop" the spec explicitly warns against.
Whether verification will later gate ranked/financial features is an **unresolved product
decision** (`docs/unresolved-decisions.md`); the reminder policy is a configurable object for
exactly that reason.

## What is explicitly NOT implemented

- Real Google Sign-In / Sign in with Apple SDK integration (buttons call the same repository
  interface; the mock simulates success without any real OAuth round trip).
- Server-side session/token validation, refresh-token rotation, "sign out all devices" beyond a
  mock in-memory flag.
- Real password hashing/storage (there is no real backend to store anything).
- Rate limiting, credential-stuffing protection, CAPTCHA.
