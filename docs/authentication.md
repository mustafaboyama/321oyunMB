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
`sendPasswordReset`, `signOut`, `signOutAllDevices`, plus the "remember me"/biometric surface:
`hasRememberedSession`, `isBiometricLoginEnabled`, `setBiometricLoginEnabled`,
`signInWithBiometrics`.

`signInWithIdentifier` accepts either an email or a username in the `identifier` field — the
repository/backend adapter is responsible for resolving which one it is server-side (the mock
resolves it by checking for `@`) — plus an optional `rememberMe` flag (default `false`) that
decides where the resulting session is persisted; see "Session persistence" below.

## Session model

`AuthSession` is a sealed union of `AuthSession.guest()`, `AuthSession.authenticated(user, ...)`,
and `AuthSession.unauthenticated()`, broadcast via `observeSession()` (`Stream<AuthSession>`).
UI never inspects a nullable "current user" — it always switches on the session type, so a guest
screen and an authenticated screen can never accidentally share state.

## Session persistence ("remember me")

`MockAuthRepository` is constructed with two `KeyValueStore`s (see
`packages/shared_models/lib/src/key_value_store.dart`):

- `persistentSessionStorage` — the app wires this to `SecureKeyValueStore`
  (`apps/game_app/lib/app/providers/secure_key_value_store.dart`), backed by
  `flutter_secure_storage` (iOS Keychain / Android Keystore). Holds "remember me" sessions
  (30-day sliding expiry) and the biometric-login-enabled flag. **Never** backed by
  `shared_preferences`.
- `transientSessionStorage` — plain in-memory (`InMemoryKeyValueStore`) by default, recreated
  fresh every app launch. Holds guest sessions and sign-ins where the user did *not* choose
  "remember me" (30-minute expiry) — these are lost the moment the app is fully closed, by
  construction, not by an extra timer.

Choosing "remember me" at sign-in time is the single source of truth for which store a session
lands in; the two are mutually exclusive per sign-in (see `MockAuthRepository._completeSignIn`).
Declining "remember me" also clears any previously remembered session and biometric flag on that
device, since the user is signalling they don't want this device to keep recognizing them.
`continueAsGuest()` is the one exception: it never touches the persistent store, so a dormant
remembered session survives a guest browsing detour (that's what makes the login screen's
biometric quick sign-in reachable at all when the current session is `guest`, not just
`unauthenticated`).

No plaintext password is ever written to either store — only `_passwordsByEmail` (pure in-memory,
never persisted) sees one. What *is* persisted alongside the user record is a random opaque
`sessionToken`, standing in for what a real backend's access token would be; biometric sign-in
reads this back out after a successful OS prompt instead of re-checking a password (see
`AuthRepository.signInWithBiometrics`'s doc comment).

## Biometric sign-in

`BiometricAuthenticator` (`packages/app_core/lib/src/biometrics/biometric_authenticator.dart`) is
a pure-Dart interface — `checkCapability()` / `authenticate(reason:)` — kept deliberately separate
from `AuthRepository`: it only proves "this is the device owner," never sees a password, and never
talks to a session. `LocalAuthBiometricAuthenticator`
(`apps/game_app/lib/app/providers/local_auth_biometric_authenticator.dart`) is the real
implementation, wrapping the official `local_auth` plugin (Face ID/Touch ID on iOS,
BiometricPrompt on Android); `local_auth` has no Windows/Linux/web implementation, so every call
in that class is wrapped to report `BiometricCapability.unsupported` on `MissingPluginException`
rather than crash or throw.

The login screen only offers the biometric button when all of: the device reports
`BiometricCapability.available`, `AuthRepository.isBiometricLoginEnabled()` is `true`, and (an
implicit consequence of the flag only ever being settable while one exists — see
`MockAuthRepository.setBiometricLoginEnabled`) a valid remembered session exists to unlock. A
cancelled or failed OS prompt leaves the normal password form available — it is never the only way
in.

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

Verification does **not** gate access (spec §13). The reminder card is `EmailVerificationCard`
(`apps/game_app/lib/features/profile/presentation/widgets/email_verification_card.dart`) — an
app-layer widget, not a `design_system` component (an earlier version of this doc claimed a
`design_system`-level `EmailVerificationReminderBanner`; that never existed as a standalone,
reusable widget). It lives in Profile, not Home: Home's old inline banner had a real layout-overflow
bug (unbounded `Row` children — see `docs/testing.md`) and, per product decision, verification
status now belongs with the rest of the account state a user actively goes to check rather than the
landing screen.

Dismissal is persisted with a re-show cooldown (`EmailVerificationReminderPolicy`, default 7 days)
rather than showing on every app open once dismissed once — this avoids the "infinite notification
loop" the spec explicitly warns against. Profile's own small Verified/Unverified badge next to the
avatar is independent of the card's dismissal state, so verification status always stays reachable
even while the card itself is in its cooldown window.

The card also carries a one-time ticket reward for verifying — see
`docs/unresolved-decisions.md`'s "Email verification gating" and "Ticket economy numbers" sections
for the idempotency guarantee and where the reward amount comes from. Whether verification will
later gate ranked/financial features is a separate, still-unresolved product decision; the reminder
policy is a configurable object for exactly that reason.

## Social sign-in configuration gate

`MockAuthRepository`'s `googleSignInConfigured`/`appleSignInConfigured` constructor flags (wired
in `apps/game_app/lib/app/providers/core_providers.dart` from
`EnvConfig.googleOauthClientId`/`appleSignInServiceId` — both empty by `--dart-define` default,
see `docs/security.md`) gate `signInWithGoogle`/`signInWithApple`. Unconfigured (today's default)
throws `ConfigurationFailure` — a controlled, localized error — instead of the previous behavior
of always faking a successful sign-in. This is a deliberate behavior change from before this
document's biometrics/remember-me update: no build of this app has real Google/Apple client
credentials wired in yet, so both buttons currently always show that controlled error rather than
signing a demo user in. See `docs/unresolved-decisions.md` for wiring real credentials later.

## What is explicitly NOT implemented

- A real Google Sign-In / Sign in with Apple SDK round trip. The buttons, error states, and
  `AuthRepository` interface are real; what's missing is a backend to exchange a real OAuth token
  for a session, so `MockAuthRepository` never attempts one — see "Social sign-in configuration
  gate" above.
- Server-side session/token validation, refresh-token rotation, "sign out all devices" beyond a
  mock in-memory flag.
- Real password hashing/storage (there is no real backend to store anything).
- Rate limiting, credential-stuffing protection, CAPTCHA.
- OS-level biometric-gated Keychain/Keystore entries (e.g. iOS
  `KeychainAccessibility.biometryCurrentSet`). Biometric sign-in here works at the application
  level instead: a successful `local_auth` prompt is the app's own gate for reading back an
  already-stored session, not an OS-enforced one — see "Biometric sign-in" above.
