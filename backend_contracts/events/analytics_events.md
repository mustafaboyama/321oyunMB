# Analytics Events (draft ingestion contract)

See `docs/analytics-events.md` for the full, authoritative event catalogue — this file only notes
the wire-format expectation for whichever analytics provider is eventually selected.

## Envelope

```json
{
  "eventName": "game_completed",
  "properties": { "gameId": "transfer_detective", "matchId": "local-player-1", "score": 175 },
  "clientTimestamp": "2026-07-17T10:15:00Z",
  "sessionId": "opaque-session-id",
  "isTestAccount": false
}
```

`isTestAccount` must be forwarded from the auth session so a production analytics pipeline can
filter out the 4 seed accounts from `tools/seed_data/` (spec §33) without a separate join.

## Forbidden properties

`packages/app_core`'s `forbiddenAnalyticsPropertyKeys` is the authoritative denylist
(`password`, `passwordConfirmation`, `authToken`, `accessToken`, `refreshToken`, `dateOfBirth`,
`email`, `messageContent`) and is enforced client-side before any event leaves the app. A real
ingestion endpoint should still reject these server-side as defense in depth.
