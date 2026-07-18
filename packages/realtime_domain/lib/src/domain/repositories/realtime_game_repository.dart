import '../entities/room.dart';

/// Realtime multiplayer room/match contract (spec §28: create/join/leave
/// room, ready state, start countdown, match start, question delivery,
/// answer submission, state sync, reconnection, completion, result
/// validation). No Supabase Realtime/Firebase/WebSocket provider is
/// selected — the only implementation is
/// [LocalTwoPlayerSimulatorRealtimeGameRepository], development-only.
///
/// "Start countdown" and "match start" are not separate methods — they
/// are phases observable through [observeRoom] (`RoomPhase.countdown`,
/// `RoomPhase.inProgress`), matching how a real backend would push state
/// transitions rather than have the client drive them.
abstract interface class RealtimeGameRepository {
  Future<Room> createRoom({
    required String hostUserId,
    required String gameId,
    int maxPlayers = 2,
  });

  Future<Room> joinRoom({required String roomId, required String userId});

  Future<void> leaveRoom({required String roomId, required String userId});

  Future<void> setReady({
    required String roomId,
    required String userId,
    required bool isReady,
  });

  /// Emits the current room state immediately, then again on every change.
  Stream<Room> observeRoom(String roomId);

  Future<void> submitAnswer({
    required String roomId,
    required String userId,
    required int questionIndex,
    required bool isCorrect,
    required Duration elapsed,
  });

  /// `null` until the match reaches `RoomPhase.completed`.
  Future<RoomMatchResult?> getResult(String roomId);

  /// Re-synchronizes a client after a disconnect. The mock simply returns
  /// the latest known state; a real backend would resend any missed
  /// events since the client's last acknowledged state.
  Future<Room> reconnect({required String roomId, required String userId});
}
