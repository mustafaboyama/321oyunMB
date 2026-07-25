# Tournament tickets + energy economy

## Overview

Two resources, both governed by the same rules: the client only ever expresses an *intent*
(spend/grant this much), and a repository (today's `Mock*` stand-in for a real backend) computes
and owns the resulting balance. Every change is recorded as a ledger row — a balance is never a
raw mutable field. This mirrors, and extends, the pre-existing ticket-ledger design in
`tournament_domain` (spec §29: "Create a ledger-style ticket model. Do not model ticket balance as
only one editable integer.").

- **Tickets** (`packages/tournament_domain`): a discrete resource, 3 free per day plus whatever was
  purchased/earned, spent entering tournaments.
- **Energy** (`packages/energy_domain`, new): a continuously-regenerating resource, capped at 20,
  spent creating matches (2 unranked / 4 ranked), regenerating 1 point per 30 minutes.

Both are wired into the app through `apps/game_app/lib/app/providers/ticket_providers.dart` and
`energy_providers.dart`, and surfaced on Home via the wallet cluster (header) and the energy strip
card (`features/home/presentation/widgets/`).

## Ticket pools

`TicketTransaction` now carries a `pool` (`TicketPool.dailyFree` | `TicketPool.persistent`), not
just a `type`. `persistent` transactions (`purchased`, `reward`, `emailVerificationReward`) fold
over *all time* and survive the daily reset. `dailyFree` transactions — the grant itself, and any
spend debited from it — fold only over *today's* Europe/Istanbul calendar day
(`daily_game_domain`'s `istanbulDateOnly`), so yesterday's free tickets are worth 0 today without
ever needing a stored/mutable balance field:

```dart
int dailyFreeTicketBalance(List<TicketTransaction> transactions, DateTime asOf) => transactions
    .where((t) => t.pool == TicketPool.dailyFree && istanbulDateOnly(t.occurredAt) == istanbulDateOnly(asOf))
    .fold<int>(0, (sum, t) => sum + t.amount);
```

A spend that draws from both pools (free balance first, then persistent) is written as up to two
ledger rows in the same call — every row's pool stays unambiguous.

`TournamentRepository.grantDailyFreeTickets` is idempotent per Europe/Istanbul calendar day: it
scans for an existing `dailyFree` row dated today before crediting, returning `null` (a no-op) on
a repeat call the same day — `ticketSummaryProvider` calls it on every read, so simply having the
wallet chip on screen is what triggers the daily reset, not a running timer.

`TournamentRepository.enterTournament` takes a `requestId`; a retried call with the same id returns
the `TournamentEntry` already recorded for it instead of debiting a second time.

## Energy regeneration

`EnergyState` holds `currentEnergy`, `maxEnergy`, `lastEnergyUpdateAt`, `nextEnergyAt`,
`membershipType`, and `regenerationInterval` — the exact fields the product spec calls for.
`energy_regeneration.dart`'s `resolveEnergyState` is the *only* function that ever advances
`currentEnergy` forward in time — there is no background timer anywhere that mutates it directly:

```dart
EnergyState resolveEnergyState(EnergyState state, DateTime now)
```

It computes whole elapsed `regenerationInterval`s since `lastEnergyUpdateAt`, grants one point per
interval (capped at `maxEnergy`), and advances `lastEnergyUpdateAt` by exactly the whole intervals
consumed — *not* snapped to `now`. That last detail is what makes regeneration **sequential**
rather than simultaneous: spending 2 energy from a full balance leaves `lastEnergyUpdateAt` at the
spend instant, so the first point is back at +30 minutes and the second at +60 minutes, and reading
the balance at +20 minutes (nothing granted yet) then again at +30 minutes still yields exactly one
point — partial progress toward the next point is never lost or double-counted across repeated
reads.

A negative elapsed duration (the device clock moved backward) is a no-op. This defends only against
a clock moving *backward* — like `daily_game_domain`'s `istanbulDateOnly`, genuine anti-tamper needs
a real backend-supplied timestamp, which does not exist in this mock-only app yet.

**Spending from a full balance restarts the timer.** `MockEnergyRepository.spendEnergy` checks
whether the resolved balance was already at `maxEnergy` before debiting; if so, `lastEnergyUpdateAt`
is reset to the spend instant (since no timer was running while full — spec: "enerji tavandayken
sayaç çalışmamalı"). A spend that leaves the balance still below max, with a regen already ticking,
never touches `lastEnergyUpdateAt` — the in-progress countdown continues undisturbed.

## Idempotent spend / refund / grant

Every mutating `EnergyRepository` method takes a `requestId`. `spendEnergy` scans the ledger for an
existing `matchSpend` row with that id before debiting — a retried "create match" request is a
no-op that returns the already-produced state. `refundEnergy` looks up the matching `matchSpend`
row to know how much to credit back, then delegates to `grantEnergy` (which has its own
`requestId`+`reason` idempotency guard) — so a repeated refund, or a refund with no matching spend,
is always a safe no-op. `grantEnergy` caps the credited amount at `maxEnergy - currentEnergy` and
records the *actually credited* amount (which may be `0`) in the ledger row, so the reward can
never push the balance over the cap while the idempotency guard still recognizes the request on a
retry.

`apps/game_app`'s match-creation flow (`DailyGameSection._play`) generates one `requestId` per Play
Now tap, spends energy for the selected mode, and only proceeds to open the game on success; if
opening the game throws, the same `requestId` is refunded in a `catch`. If the resolved balance is
insufficient, no match starts — the user is offered Watch Ad / Go to Market / Cancel instead
(`_InsufficientEnergySheet`).

## Rewarded ads

`packages/app_core`'s `RewardedAdAdapter` interface has two adapters, matching `AnalyticsService`'s
`DebugConsoleAnalyticsAdapter`/`NoOpAnalyticsAdapter` convention: `MockRewardedAdAdapter`
(development-only, always completes after a short simulated delay) and
`UnavailableRewardedAdAdapter` (the safe default everywhere else — always reports "not available").
`energy_providers.dart`'s `watchRewardedAdForEnergy` is the single call site that decides when a
reward is earned: only `AdResultStatus.completed` grants energy (never close/skip/fail), via
`grantEnergy(reason: adReward, requestId: <ad-session-id>)`, so a duplicate completion callback
can't grant twice. Gold members (`EnergyState.membershipType == MembershipTier.gold`) never see the
watch-ad affordance at all, on Home or on Market.

## Persistence

`MockTournamentRepository`, `MockEnergyRepository`, and `packages/store_domain`'s
`MockGoldMembershipRepository`/`MockPurchaseRepository` are all `KeyValueStore`-backed (matching
`MockDailyGameRepository`), so ticket/energy/Gold/purchase state survives an app hot-restart in dev
like every other mutable-state mock in this codebase — unlike `MockProfileRepository`'s plain
in-memory storage, which is the outlier, not the template, for new mutable domain state.

## Purchases (`packages/store_domain`)

Energy packs, ticket packs, and Gold membership are all purchasable via one `PurchaseRepository`,
which never lets the client submit a resulting balance — only an intent ("buy this productId"):

```dart
Future<PurchaseOutcome> purchaseProduct({required userId, required productId, required platform})
```

`MockPurchaseRepository` calls the injected `PurchaseAdapter` (mirroring `RewardedAdAdapter`'s
`MockRewardedAdAdapter`/`UnavailableRewardedAdAdapter` split — development gets a mock that always
completes, every other build gets the safe "not available" default), and **only** on a completed
result routes the grant by `ProductKind`: `energy` → `EnergyRepository.grantEnergy`, `ticket` →
`TournamentRepository.grantPurchasedTickets` (always `TicketPool.persistent`, never
`dailyFree`), `goldMembership` → `GoldMembershipRepository.activateGold` +
`EnergyRepository.setMaxEnergy`. Idempotency is keyed on the **adapter-issued transaction id**
(never a client-generated one — a real store SDK can redeliver the same completed transaction, so
the id can't be known in advance), checked in `store_domain`'s own `PurchaseRecord` ledger *and*
independently again inside `energy_domain`/`tournament_domain`'s own idempotency guards — defense
in depth, not reliance on a single check. `ProductCatalogConfig` holds every price/amount (never
hardcoded in a widget); ticket purchases are additionally gated by `market_screen.dart`'s
`tournamentPurchasesEnabled` flag until tournaments themselves launch.

## Gold membership

A subscription-like entitlement, resolved fresh from an activation ledger (`GoldMembershipState
{userId, isActive, expiresAt}`) rather than a stored boolean — the same "derive, don't store"
philosophy as ticket/energy balances. Gold **only** raises `EnergyEconomyConfig.maxEnergy` (20) to
`goldMaxEnergy` (40) — it never grants a daily top-up to that amount (spec: "Gold, kullanıcıya her
gün 40 enerji vermesin. Yalnızca maksimum kapasiteyi 40'a çıkarsın"). `energyStateProvider` is the
one place that compares the resolved Gold status to the current energy cap and calls
`EnergyRepository.setMaxEnergy` to reconcile them — the same lazy "reconcile-then-read" shape
already used for the daily free-ticket grant, since this mock-only app has no background job to do
it proactively. On expiry, the cap drops back to 20 without ever forcibly deleting energy above
that — if the balance was, say, 35/40, it becomes 35/20 (visually clamped, never truncated) and
simply stops regenerating (per `resolveEnergyState`'s existing `currentEnergy >= maxEnergy`
early-return) until a spend brings it back under 20.

## Known limitations / follow-ups

- No real backend clock — every "server time" reference in this document is `DateTime.now()`
  behind an optional `now` parameter, the same seam every other mock repository uses, ready for a
  one-line swap once a real backend exists.
- No real store/payment provider is connected — see `docs/unresolved-decisions.md`'s "Payment
  provider" entry for exactly what `store_domain`'s adapter seam does and doesn't cover today.
- The Market screen's real-money ticket-purchase tiles render in a disabled/"coming soon" state
  while `tournamentPurchasesEnabled` is `false` — energy and Gold purchases are not gated by this
  flag and are live-testable in development today.
