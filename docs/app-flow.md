# Application Flow

All flows below are implemented in `apps/game_app` using `go_router` redirects driven by
Riverpod providers (`authSessionProvider`, `onboardingStateProvider`). Diagrams reflect the
routes as implemented, not an aspirational future state.

## Guest flow

```mermaid
flowchart TD
    A[Splash] --> B{Device language supported?}
    B -->|Yes| C[Open in device language]
    B -->|No| D[Open in English]
    C --> E[Language selection popup]
    D --> E
    E --> F[Welcome screen]
    F --> G[Continue as guest]
    G --> H[Home - guest mode]
    H --> I{Guest attempts restricted action}
    I --> J[AuthGate modal: explain + Register/Sign in/Cancel]
    J -->|Cancel| H
    J -->|Register or Sign in| K[Registration / Auth flow]
```

## Registration flow

```mermaid
flowchart TD
    A[Welcome or AuthGate] --> B[Register with email]
    B --> C[Fill: email, password, confirm, username,
    nickname, country, ToS, privacy, marketing pref]
    C --> D{Validation passes?}
    D -->|No| C
    D -->|Yes| E[MockAuthRepository.registerWithEmail]
    E --> F[Session created - unverified email]
    F --> I[Tutorial - shown once per account
    per tutorial content version]
    I -->|Skip or complete| J[Authenticated Home]
```

Favorite team and interests are **not** part of this mandatory sequence. Favorite team is an
on-demand editor reached from Profile (`/onboarding/favorite-team` — the route path is a holdover,
not a statement that it's still an onboarding step); interests has no UI entry point at all today.
See `docs/unresolved-decisions.md` if that ever needs reviving as a real feature. Date of birth is
not collected at registration — see `docs/authentication.md`.

## Social sign-in completion flow

```mermaid
flowchart TD
    A[Welcome] --> B[Sign in with Google / Apple]
    B --> C[MockAuthRepository.signInWithGoogle/Apple]
    C --> D{Profile complete?}
    D -->|Missing username/country| E[Complete profile screen]
    D -->|Complete| H[Tutorial - shown once per account
    per tutorial content version]
    E --> H
    H --> I[Authenticated Home]
```

## Returning user flow

```mermaid
flowchart TD
    A[Splash] --> B{Persisted session valid?}
    B -->|Authenticated, has seen current tutorial version| C[Authenticated Home]
    B -->|Authenticated, tutorial not seen at current version| D[Tutorial]
    B -->|Guest session persisted| E[Home - guest mode,
    language preserved]
    B -->|No session| F[Welcome screen]
```

## Tutorial flow

```mermaid
flowchart TD
    A[Tutorial triggered: new account after registration,
    OR lastSeenTutorialVersion < kCurrentTutorialVersion,
    OR Settings > Replay tutorial] --> B[Step 1/10 - real app screen
    dimmed behind the step card]
    B --> C[Next / Back / Skip]
    C -->|Skip at any step| J[TutorialProgress.skipped = true]
    C -->|Next through step 10, tap Done| I[TutorialProgress.completed = true]
    I --> H[setLastSeenTutorialVersion
    kCurrentTutorialVersion]
    J --> H
    H --> K[Home]
```

## Günün Oyunu (Daily Game) flow

See `docs/daily-game.md` for the full data model and rotation formula.

```mermaid
flowchart TD
    A[Home renders] --> B[dailyGameProvider resolves
    for today - Europe/Istanbul]
    B --> C{Manual override
    set for today?}
    C -->|Yes| D[Use admin's manual selection]
    C -->|No| E[Use automatic rotation:
    activeGames daysSinceEpoch % length]
    D --> F[Günün Oyunu card +
    Hemen Oyna button - same gameId]
    E --> F
    F --> G{User taps
    Hemen Oyna}
    G --> H[AuthGate.ensureAuthenticated]
    H -->|Guest| I[AuthGate modal]
    H -->|Authenticated| J[Push resolved game route]
```

```mermaid
flowchart TD
    A[Admin opens Game Configuration
    - /game-config, manageGameConfig permission] --> B[Pick a date:
    today or a future date]
    B --> C{Set or clear
    a manual selection?}
    C -->|Set| D[setManualDailyGame:
    date, gameId, createdBy]
    C -->|Clear| E[clearManualDailyGame:
    date reverts to automatic]
    D --> F[That date now resolves
    to the manual pick]
    E --> G[That date now resolves
    to the automatic pick]
```

## Auth gate flow

```mermaid
flowchart TD
    A[Guest taps restricted action:
    start game / join room / add friend / join clan /
    ranked play / tournament entry / ticket purchase /
    report / account-only profile feature] --> B[AuthGateService.require]
    B --> C{Is authenticated non-guest?}
    C -->|Yes| D[Perform action]
    C -->|No| E[Show AuthGate modal]
    E --> F{User choice}
    F -->|Register| G[Registration flow]
    F -->|Sign in| H[Sign-in flow]
    F -->|Cancel| I[Remain on current screen, no action taken]
```
