import 'package:equatable/equatable.dart';
import 'package:game_engine/game_engine.dart';

enum RoomPhase {
  waitingForPlayers,
  countdown,
  inProgress,
  completed,
  abandoned,
}

/// A 1v1/room lobby-through-match snapshot (spec §28). [matchSeed] is
/// assigned at creation so every member can independently generate the
/// same deterministic question order once the match starts.
final class Room extends Equatable {
  const Room({
    required this.roomId,
    required this.hostUserId,
    required this.gameId,
    required this.maxPlayers,
    required this.memberUserIds,
    required this.readyUserIds,
    required this.phase,
    required this.matchSeed,
    required this.totalQuestions,
    required this.currentQuestionIndex,
  });

  final String roomId;
  final String hostUserId;
  final String gameId;
  final int maxPlayers;
  final List<String> memberUserIds;
  final Set<String> readyUserIds;
  final RoomPhase phase;
  final MatchSeed matchSeed;
  final int totalQuestions;
  final int currentQuestionIndex;

  bool get isFull => memberUserIds.length >= maxPlayers;
  bool get allMembersReady =>
      memberUserIds.isNotEmpty && memberUserIds.every(readyUserIds.contains);

  Room copyWith({
    List<String>? memberUserIds,
    Set<String>? readyUserIds,
    RoomPhase? phase,
    int? currentQuestionIndex,
  }) => Room(
    roomId: roomId,
    hostUserId: hostUserId,
    gameId: gameId,
    maxPlayers: maxPlayers,
    memberUserIds: memberUserIds ?? this.memberUserIds,
    readyUserIds: readyUserIds ?? this.readyUserIds,
    phase: phase ?? this.phase,
    matchSeed: matchSeed,
    totalQuestions: totalQuestions,
    currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
  );

  @override
  List<Object?> get props => [
    roomId,
    hostUserId,
    gameId,
    maxPlayers,
    memberUserIds,
    readyUserIds,
    phase,
    matchSeed,
    totalQuestions,
    currentQuestionIndex,
  ];
}

/// Simplified per-question outcome exchanged over the realtime channel:
/// `isCorrect` rather than the raw answer value, so this contract stays
/// independent of any specific game's answer type (yes/no, ordering,
/// numeric estimate, ...) — see `docs/game-rules.md`.
final class RoomAnswerSubmission extends Equatable {
  const RoomAnswerSubmission({
    required this.userId,
    required this.questionIndex,
    required this.isCorrect,
    required this.elapsed,
  });

  final String userId;
  final int questionIndex;
  final bool isCorrect;
  final Duration elapsed;

  @override
  List<Object?> get props => [userId, questionIndex, isCorrect, elapsed];
}

/// Final scoreboard for a completed room match. Produced today only by
/// the local mock — spec §24/§28 requires this to be server-authoritative
/// once any ranked/online mode is real (see `docs/security.md`).
final class RoomMatchResult extends Equatable {
  const RoomMatchResult({
    required this.roomId,
    required this.scoresByUserId,
    required this.completedAt,
  });

  final String roomId;
  final Map<String, int> scoresByUserId;
  final DateTime completedAt;

  @override
  List<Object?> get props => [roomId, scoresByUserId, completedAt];
}
