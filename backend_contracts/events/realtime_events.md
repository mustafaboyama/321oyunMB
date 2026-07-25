# Realtime Events (draft contract)

Mirrors `realtime_domain`'s `RealtimeGameRepository` interface and `Room`/`RoomPhase` entities
(`packages/realtime_domain/lib/src/domain/`). No realtime provider has been selected — see
`docs/unresolved-decisions.md`. This document describes the event shapes a future WebSocket/Realtime
channel should emit; nothing here is wired to a network transport today (only the local
`LocalTwoPlayerSimulatorRealtimeGameRepository` mock).

## Channel: `room:{roomId}`

| Event | Payload | Fired when |
|---|---|---|
| `room.updated` | `Room` (roomId, hostUserId, gameId, maxPlayers, memberUserIds, readyUserIds, phase, matchSeed, totalQuestions, currentQuestionIndex) | Any membership, ready-state, or phase change |
| `room.answer_submitted` | `{ userId, questionIndex, isCorrect, elapsed }` | A member submits an answer for the current question |
| `room.completed` | `RoomMatchResult` (roomId, scoresByUserId, completedAt) | `phase` reaches `completed` |

## Phases (`RoomPhase`)

`waitingForPlayers` → `countdown` → `inProgress` → `completed` (or `abandoned` if a member leaves
mid-match).

## Server-authoritative result validation

Per `docs/security.md`: once a real backend exists, `room.answer_submitted` payloads are inputs
only. The server — not the client — computes `RoomMatchResult`, using the same `ScoringStrategy`
classes from `packages/game_engine` that the client uses locally for single-player practice.
