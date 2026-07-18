import 'dart:async';
import 'dart:math';

import 'package:game_engine/game_engine.dart';

import '../domain/entities/room.dart';
import '../domain/repositories/realtime_game_repository.dart';

/// DEVELOPMENT-ONLY [RealtimeGameRepository] that simulates a second
/// "bot" player entirely on-device — spec §28: "Create a
/// RealtimeGameRepository interface and a mock local implementation that
/// can simulate two players for development." There is no network
/// activity, no server, and no result validation here; see
/// `docs/game-rules.md` for the future server-authoritative flow.
final class LocalTwoPlayerSimulatorRealtimeGameRepository
    implements RealtimeGameRepository {
  LocalTwoPlayerSimulatorRealtimeGameRepository({
    this.botUserId = 'bot',
    this.totalQuestions = 5,
    this.botJoinDelay = const Duration(milliseconds: 300),
    this.botReadyDelay = const Duration(milliseconds: 200),
    this.countdownDuration = const Duration(milliseconds: 500),
    this.botAnswerDelay = const Duration(milliseconds: 250),
  });

  final String botUserId;
  final int totalQuestions;
  final Duration botJoinDelay;
  final Duration botReadyDelay;
  final Duration countdownDuration;
  final Duration botAnswerDelay;

  final Map<String, Room> _rooms = {};
  final Map<String, StreamController<Room>> _roomControllers = {};
  final Map<String, Map<int, Set<String>>> _answeredUserIdsByQuestion = {};
  final Map<String, Map<String, int>> _scoresByUserId = {};
  final Map<String, RoomMatchResult> _results = {};
  int _roomCounter = 0;

  @override
  Future<Room> createRoom({
    required String hostUserId,
    required String gameId,
    int maxPlayers = 2,
  }) async {
    final roomId =
        'room-${_roomCounter++}-${DateTime.now().microsecondsSinceEpoch}';
    final room = Room(
      roomId: roomId,
      hostUserId: hostUserId,
      gameId: gameId,
      maxPlayers: maxPlayers,
      memberUserIds: [hostUserId],
      readyUserIds: const {},
      phase: RoomPhase.waitingForPlayers,
      matchSeed: MatchSeed.generate(),
      totalQuestions: totalQuestions,
      currentQuestionIndex: 0,
    );
    _rooms[roomId] = room;
    _answeredUserIdsByQuestion[roomId] = {};
    _scoresByUserId[roomId] = {hostUserId: 0, botUserId: 0};
    _emit(room);

    if (maxPlayers > 1) {
      unawaited(Future.delayed(botJoinDelay, () => _botJoin(roomId)));
    }
    return room;
  }

  @override
  Future<Room> joinRoom({
    required String roomId,
    required String userId,
  }) async {
    final room = _require(roomId);
    if (room.memberUserIds.contains(userId) || room.isFull) return room;
    final updated = room.copyWith(
      memberUserIds: [...room.memberUserIds, userId],
    );
    _rooms[roomId] = updated;
    _emit(updated);
    return updated;
  }

  @override
  Future<void> leaveRoom({
    required String roomId,
    required String userId,
  }) async {
    final room = _require(roomId);
    final updated = room.copyWith(
      memberUserIds: room.memberUserIds.where((id) => id != userId).toList(),
      phase: room.phase == RoomPhase.inProgress
          ? RoomPhase.abandoned
          : room.phase,
    );
    _rooms[roomId] = updated;
    _emit(updated);
  }

  @override
  Future<void> setReady({
    required String roomId,
    required String userId,
    required bool isReady,
  }) async {
    final room = _require(roomId);
    final readyIds = Set<String>.of(room.readyUserIds);
    isReady ? readyIds.add(userId) : readyIds.remove(userId);
    final updated = room.copyWith(readyUserIds: readyIds);
    _rooms[roomId] = updated;
    _emit(updated);

    if (isReady &&
        userId != botUserId &&
        room.memberUserIds.contains(botUserId)) {
      unawaited(Future.delayed(botReadyDelay, () => _botReady(roomId)));
    }
    if (updated.allMembersReady && updated.isFull) {
      unawaited(_startCountdown(roomId));
    }
  }

  @override
  Stream<Room> observeRoom(String roomId) {
    final controller = _roomControllers.putIfAbsent(
      roomId,
      () => StreamController<Room>.broadcast(),
    );
    return Stream.multi((multi) {
      final existing = _rooms[roomId];
      if (existing != null) multi.add(existing);
      final sub = controller.stream.listen(multi.add, onDone: multi.close);
      multi.onCancel = sub.cancel;
    });
  }

  @override
  Future<void> submitAnswer({
    required String roomId,
    required String userId,
    required int questionIndex,
    required bool isCorrect,
    required Duration elapsed,
  }) async {
    final room = _require(roomId);
    if (room.phase != RoomPhase.inProgress ||
        questionIndex != room.currentQuestionIndex) {
      return;
    }

    if (isCorrect) {
      _scoresByUserId[roomId]![userId] =
          (_scoresByUserId[roomId]![userId] ?? 0) + 1;
    }
    _answeredUserIdsByQuestion[roomId]!
        .putIfAbsent(questionIndex, () => {})
        .add(userId);

    if (userId != botUserId && room.memberUserIds.contains(botUserId)) {
      unawaited(
        Future.delayed(botAnswerDelay, () => _botAnswer(roomId, questionIndex)),
      );
    }
    _maybeAdvanceQuestion(roomId, questionIndex);
  }

  @override
  Future<RoomMatchResult?> getResult(String roomId) async => _results[roomId];

  @override
  Future<Room> reconnect({
    required String roomId,
    required String userId,
  }) async => _require(roomId);

  Future<void> _botJoin(String roomId) async {
    final room = _rooms[roomId];
    if (room == null || room.isFull) return;
    await joinRoom(roomId: roomId, userId: botUserId);
  }

  Future<void> _botReady(String roomId) async {
    final room = _rooms[roomId];
    if (room == null) return;
    await setReady(roomId: roomId, userId: botUserId, isReady: true);
  }

  Future<void> _startCountdown(String roomId) async {
    final room = _rooms[roomId];
    if (room == null) return;
    _rooms[roomId] = room.copyWith(phase: RoomPhase.countdown);
    _emit(_rooms[roomId]!);

    await Future<void>.delayed(countdownDuration);
    final started = _rooms[roomId];
    if (started == null || started.phase != RoomPhase.countdown) return;
    _rooms[roomId] = started.copyWith(
      phase: RoomPhase.inProgress,
      currentQuestionIndex: 0,
    );
    _emit(_rooms[roomId]!);
  }

  Future<void> _botAnswer(String roomId, int questionIndex) async {
    final room = _rooms[roomId];
    if (room == null ||
        room.phase != RoomPhase.inProgress ||
        room.currentQuestionIndex != questionIndex) {
      return;
    }
    final random = Random(room.matchSeed.value + questionIndex);
    final isCorrect = random.nextDouble() < 0.6;
    await submitAnswer(
      roomId: roomId,
      userId: botUserId,
      questionIndex: questionIndex,
      isCorrect: isCorrect,
      elapsed: Duration(milliseconds: 500 + random.nextInt(1500)),
    );
  }

  void _maybeAdvanceQuestion(String roomId, int questionIndex) {
    final room = _rooms[roomId];
    if (room == null) return;
    final answered =
        _answeredUserIdsByQuestion[roomId]![questionIndex] ?? const {};
    if (!room.memberUserIds.every(answered.contains)) return;

    if (questionIndex + 1 >= room.totalQuestions) {
      _rooms[roomId] = room.copyWith(phase: RoomPhase.completed);
      _results[roomId] = RoomMatchResult(
        roomId: roomId,
        scoresByUserId: Map.of(_scoresByUserId[roomId]!),
        completedAt: DateTime.now(),
      );
    } else {
      _rooms[roomId] = room.copyWith(currentQuestionIndex: questionIndex + 1);
    }
    _emit(_rooms[roomId]!);
  }

  Room _require(String roomId) {
    final room = _rooms[roomId];
    if (room == null) throw StateError('No room found for id $roomId');
    return room;
  }

  void _emit(Room room) {
    _roomControllers
        .putIfAbsent(room.roomId, () => StreamController<Room>.broadcast())
        .add(room);
  }
}
