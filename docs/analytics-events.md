# Analytics Events

## Status

Fully implemented as an abstraction; **not connected to any analytics provider.** `packages/app_core`
defines every event type and two adapters: `DebugConsoleAnalyticsAdapter` (prints to console, used in
development) and `NoOpAnalyticsAdapter` (discards everything, used in tests and as the safe default
outside development). See `docs/architecture.md` for why the implementation lives in `app_core`
rather than in `packages/analytics_domain` (a thin re-export).

## Event catalogue

Every event is a typed factory constructor on `AnalyticsEvent` (`packages/app_core/lib/src/analytics/analytics_event.dart`)
— there is no free-form "track(string, map)" call anywhere in the codebase, so an unrecognized event
name is a compile error, not a silent typo in production data.

| Event | Fired when |
|---|---|
| `app_open` | App launch (wire-up point: `main.dart`; not yet called — tracked in roadmap) |
| `language_selected` | User confirms a language on the language popup or in Settings |
| `guest_mode_started` | User taps "Continue as guest" |
| `registration_started` | User taps the register submit button (before validation) |
| `registration_completed` | `MockAuthRepository.registerWithEmail` succeeds |
| `sign_in_completed` | Email/username or social sign-in succeeds |
| `email_verification_reminder_viewed` | `EmailVerificationCard` (in Profile) renders for an unverified, non-dismissed user |
| `email_verification_reward_granted` | `TournamentRepository.grantEmailVerificationReward` newly grants the reward (never fires on a repeat/idempotent no-op) |
| `tutorial_started` | Tutorial begins (first view or replay from Settings) |
| `tutorial_step_completed` | User taps Next on a tutorial step |
| `tutorial_skipped` | User taps Skip on the tutorial |
| `tutorial_completed` | User taps Done on the final tutorial step |
| `home_viewed` | Home screen first frame |
| `game_catalog_viewed` | Game catalogue screen first frame |
| `game_selected` | User taps any game card (before the auth gate, if any) |
| `game_started` | A game screen generates its first question / "play again" |
| `question_answered` | *(defined, not yet wired into the 3 playable games — roadmap)* |
| `game_completed` | User submits an answer that ends a mock match |
| `game_abandoned` | *(defined, not yet wired — no mid-game exit tracking yet)* |
| `profile_viewed` | Profile screen first frame |
| `favorite_team_selected` | User picks a team from Profile's on-demand favorite-team editor (no longer a mandatory onboarding step) |
| `daily_game_viewed` | Home's Günün Oyunu card renders with a resolved selection (`source` is `automatic`/`manual`, never a user id) |
| `play_now_tapped` | User taps the "Hemen Oyna" button (fires before the auth gate/navigation, regardless of outcome) |
| `auth_gate_viewed` | `AuthGate.ensureAuthenticated` shows the modal to a non-authenticated user |
| `friend_invite_started` | *(defined for `social_domain`'s future UI — not wired, no UI yet)* |
| `online_room_created` | *(defined for `realtime_domain`'s future UI — not wired, no UI yet)* |
| `online_room_joined` | *(defined for `realtime_domain`'s future UI — not wired, no UI yet)* |
| `report_submitted` | *(defined for `moderation_domain`'s future UI — not wired, no UI yet)* |
| `notification_opened` | *(defined for `notification_domain`'s future UI — not wired, no UI yet)* |

Events marked "not yet wired" exist as typed, tested factory constructors (see
`packages/app_core/test/analytics_event_test.dart`) so the moment the corresponding UI is built, the
event is already there — no schema work needed.

## Privacy rules (enforced, not just documented)

`AnalyticsEvent.validate()` — called by `DebugConsoleAnalyticsAdapter` before every log line — throws
if any property key is in `forbiddenAnalyticsPropertyKeys`: `password`, `passwordConfirmation`,
`authToken`, `accessToken`, `refreshToken`, `dateOfBirth`, `email`, `messageContent`. This is a runtime
guard, not just a convention — see the parameterized test in `analytics_event_test.dart` that checks
every forbidden key actually throws.
