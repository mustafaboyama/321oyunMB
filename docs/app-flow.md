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
    display name, DOB, country, ToS, privacy, marketing pref]
    C --> D{Validation passes?}
    D -->|No| C
    D -->|Yes| E[MockAuthRepository.registerWithEmail]
    E --> F[Session created - unverified email]
    F --> G[Favorite team prompt - optional]
    G -->|Skip or select| H[Interests prompt - optional]
    H -->|Skip or select| I[Tutorial - optional]
    I -->|Skip or complete| J[Authenticated Home]
```

## Social sign-in completion flow

```mermaid
flowchart TD
    A[Welcome] --> B[Sign in with Google / Apple]
    B --> C[MockAuthRepository.signInWithGoogle/Apple]
    C --> D{Profile complete?}
    D -->|Missing username/DOB/country| E[Complete profile screen]
    D -->|Complete| F[Favorite team prompt]
    E --> F
    F --> G[Interests prompt]
    G --> H[Tutorial]
    H --> I[Authenticated Home]
```

## Returning user flow

```mermaid
flowchart TD
    A[Splash] --> B{Persisted session valid?}
    B -->|Authenticated, onboarding complete| C[Authenticated Home]
    B -->|Authenticated, onboarding incomplete| D[Resume at first incomplete
    onboarding step: favorite team / interests / tutorial]
    B -->|Guest session persisted| E[Home - guest mode,
    language preserved]
    B -->|No session| F[Welcome screen]
```

## Tutorial flow

```mermaid
flowchart TD
    A[Tutorial triggered:
    first authenticated home OR Settings > Replay tutorial] --> B[Step 1/10]
    B --> C[Next / Back / Skip]
    C -->|Skip at any step| J[Mark tutorialCompleted=false,
    tutorialDismissed=true]
    C -->|Next through step 10| I[Step 10/10]
    I --> H[Mark tutorialCompleted=true]
    H --> K[Home]
    J --> K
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
