import 'package:realtime_domain/realtime_domain.dart';
import 'package:test/test.dart';

LocalTwoPlayerSimulatorRealtimeGameRepository _fastRepository() =>
    LocalTwoPlayerSimulatorRealtimeGameRepository(
      totalQuestions: 3,
      botJoinDelay: const Duration(milliseconds: 5),
      botReadyDelay: const Duration(milliseconds: 5),
      countdownDuration: const Duration(milliseconds: 5),
      botAnswerDelay: const Duration(milliseconds: 5),
    );

Future<Room> _waitForPhase(
  RealtimeGameRepository repository,
  String roomId,
  RoomPhase phase,
) {
  return repository
      .observeRoom(roomId)
      .firstWhere((room) => room.phase == phase);
}

void main() {
  group('createRoom', () {
    test('starts with only the host as a member', () async {
      final repository = _fastRepository();
      final room = await repository.createRoom(
        hostUserId: 'host-1',
        gameId: 'transfer_detective',
      );
      expect(room.memberUserIds, ['host-1']);
      expect(room.phase, RoomPhase.waitingForPlayers);
    });

    test('a bot joins automatically shortly after creation', () async {
      final repository = _fastRepository();
      final room = await repository.createRoom(
        hostUserId: 'host-1',
        gameId: 'transfer_detective',
      );
      final updated = await repository
          .observeRoom(room.roomId)
          .firstWhere((r) => r.memberUserIds.length == 2);
      expect(updated.memberUserIds, containsAll(['host-1', 'bot']));
    });
  });

  group('room lifecycle', () {
    test('reaches inProgress once both players are ready', () async {
      final repository = _fastRepository();
      final room = await repository.createRoom(
        hostUserId: 'host-1',
        gameId: 'transfer_detective',
      );
      await repository
          .observeRoom(room.roomId)
          .firstWhere((r) => r.memberUserIds.length == 2);

      await repository.setReady(
        roomId: room.roomId,
        userId: 'host-1',
        isReady: true,
      );

      final inProgress = await _waitForPhase(
        repository,
        room.roomId,
        RoomPhase.inProgress,
      );
      expect(inProgress.currentQuestionIndex, 0);
    });

    test(
      'completes after totalQuestions rounds and produces a result',
      () async {
        final repository = _fastRepository();
        final room = await repository.createRoom(
          hostUserId: 'host-1',
          gameId: 'transfer_detective',
        );
        await repository
            .observeRoom(room.roomId)
            .firstWhere((r) => r.memberUserIds.length == 2);
        await repository.setReady(
          roomId: room.roomId,
          userId: 'host-1',
          isReady: true,
        );
        await _waitForPhase(repository, room.roomId, RoomPhase.inProgress);

        for (var i = 0; i < 3; i++) {
          final current = await repository.observeRoom(room.roomId).first;
          if (current.phase == RoomPhase.completed) break;
          await repository.submitAnswer(
            roomId: room.roomId,
            userId: 'host-1',
            questionIndex: current.currentQuestionIndex,
            isCorrect: true,
            elapsed: const Duration(milliseconds: 500),
          );
          await Future<void>.delayed(const Duration(milliseconds: 30));
        }

        final completed = await _waitForPhase(
          repository,
          room.roomId,
          RoomPhase.completed,
        );
        expect(completed.phase, RoomPhase.completed);

        final result = await repository.getResult(room.roomId);
        expect(result, isNotNull);
        expect(result!.scoresByUserId.keys, containsAll(['host-1', 'bot']));
      },
    );
  });

  group('leaveRoom', () {
    test('removes the member from the room', () async {
      final repository = _fastRepository();
      final room = await repository.createRoom(
        hostUserId: 'host-1',
        gameId: 'transfer_detective',
      );
      await repository.leaveRoom(roomId: room.roomId, userId: 'host-1');
      final updated = await repository.observeRoom(room.roomId).first;
      expect(updated.memberUserIds, isNot(contains('host-1')));
    });
  });

  group('getResult', () {
    test('is null before the match completes', () async {
      final repository = _fastRepository();
      final room = await repository.createRoom(
        hostUserId: 'host-1',
        gameId: 'transfer_detective',
      );
      expect(await repository.getResult(room.roomId), isNull);
    });
  });

  group('reconnect', () {
    test('returns the latest known room state', () async {
      final repository = _fastRepository();
      final room = await repository.createRoom(
        hostUserId: 'host-1',
        gameId: 'transfer_detective',
      );
      final reconnected = await repository.reconnect(
        roomId: room.roomId,
        userId: 'host-1',
      );
      expect(reconnected.roomId, room.roomId);
    });
  });
}
