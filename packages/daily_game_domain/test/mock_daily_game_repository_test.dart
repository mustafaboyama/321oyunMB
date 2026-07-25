import 'package:daily_game_domain/daily_game_domain.dart';
import 'package:shared_models/shared_models.dart';
import 'package:test/test.dart';

void main() {
  late MockDailyGameRepository repository;
  final epoch = DateTime.utc(2025);
  const games = ['a', 'b', 'c'];

  setUp(() {
    repository = MockDailyGameRepository(
      store: InMemoryKeyValueStore(),
      config: DailyGameConfig(epoch: epoch),
    );
  });

  group('automatic rotation (no override)', () {
    test('resolves the automatic pick for a given date', () async {
      final selection = await repository.getDailyGame(
        activeGameIdsInOrder: games,
        date: DateTime.utc(2025, 1, 2),
      );
      expect(selection?.gameId, 'b');
      expect(selection?.source, DailyGameSource.automatic);
      expect(selection?.timezone, 'Europe/Istanbul');
      expect(selection?.createdBy, isNull);
    });

    test('inactive games are excluded — a game omitted from '
        'activeGameIdsInOrder can never be selected', () async {
      // "b" and "c" are simulated as inactive by simply not being in
      // the list the caller supplies — exactly how the app layer
      // filters `gameCatalog` by `isPlayable` before calling in.
      final selection = await repository.getDailyGame(
        activeGameIdsInOrder: const ['a'],
        date: DateTime.utc(2025, 1, 2),
      );
      expect(selection?.gameId, 'a');
    });

    test('no active games resolves to null, not a crash', () async {
      final selection = await repository.getDailyGame(
        activeGameIdsInOrder: const [],
        date: DateTime.utc(2025, 1, 2),
      );
      expect(selection, isNull);
    });
  });

  group('manual override', () {
    test('takes precedence over the automatic rotation', () async {
      await repository.setManualDailyGame(
        date: DateTime.utc(2025, 1, 2),
        gameId: 'z',
        createdBy: 'admin-1',
      );

      final selection = await repository.getDailyGame(
        activeGameIdsInOrder: games,
        date: DateTime.utc(2025, 1, 2),
      );

      expect(selection?.gameId, 'z');
      expect(selection?.source, DailyGameSource.manual);
      expect(selection?.createdBy, 'admin-1');
    });

    test('setting a new override for the same date replaces the previous '
        'one rather than creating a second conflicting selection', () async {
      await repository.setManualDailyGame(
        date: DateTime.utc(2025, 1, 2),
        gameId: 'first-pick',
        createdBy: 'admin-1',
      );
      await repository.setManualDailyGame(
        date: DateTime.utc(2025, 1, 2),
        gameId: 'second-pick',
        createdBy: 'admin-2',
      );

      final override = await repository.getManualOverride(
        DateTime.utc(2025, 1, 2),
      );

      expect(override?.gameId, 'second-pick');
      expect(override?.createdBy, 'admin-2');
    });

    test('does not affect other dates', () async {
      await repository.setManualDailyGame(
        date: DateTime.utc(2025, 1, 2),
        gameId: 'z',
        createdBy: 'admin-1',
      );

      final otherDay = await repository.getDailyGame(
        activeGameIdsInOrder: games,
        date: DateTime.utc(2025, 1, 3),
      );

      expect(otherDay?.source, DailyGameSource.automatic);
      expect(otherDay?.gameId, 'c');
    });

    test('can be scheduled for a future date ahead of today', () async {
      final future = DateTime.utc(2025, 12, 25);
      await repository.setManualDailyGame(
        date: future,
        gameId: 'holiday-special',
        createdBy: 'admin-1',
      );

      final override = await repository.getManualOverride(future);
      expect(override?.gameId, 'holiday-special');
    });

    test('removing an override reverts that date to the automatic '
        'algorithm', () async {
      final date = DateTime.utc(2025, 1, 2);
      await repository.setManualDailyGame(
        date: date,
        gameId: 'z',
        createdBy: 'admin-1',
      );
      expect(
        (await repository.getDailyGame(
          activeGameIdsInOrder: games,
          date: date,
        ))?.source,
        DailyGameSource.manual,
      );

      await repository.clearManualDailyGame(date);

      final selection = await repository.getDailyGame(
        activeGameIdsInOrder: games,
        date: date,
      );
      expect(selection?.source, DailyGameSource.automatic);
      expect(selection?.gameId, 'b');
      expect(await repository.getManualOverride(date), isNull);
    });

    test('clearing a date with no override is a harmless no-op', () async {
      expect(
        () => repository.clearManualDailyGame(DateTime.utc(2025, 1, 2)),
        returnsNormally,
      );
    });

    test('persists across a fresh repository instance sharing the same '
        'store (survives a restart)', () async {
      final store = InMemoryKeyValueStore();
      final first = MockDailyGameRepository(
        store: store,
        config: DailyGameConfig(epoch: epoch),
      );
      await first.setManualDailyGame(
        date: DateTime.utc(2025, 1, 2),
        gameId: 'z',
        createdBy: 'admin-1',
      );

      final second = MockDailyGameRepository(
        store: store,
        config: DailyGameConfig(epoch: epoch),
      );
      final override = await second.getManualOverride(DateTime.utc(2025, 1, 2));

      expect(override?.gameId, 'z');
    });
  });

  group('day-change / "after midnight" behavior', () {
    test('the same repository, queried for two different Istanbul calendar '
        'days, returns different automatic selections — simulating the '
        'app staying open across midnight and re-querying with the new '
        'date after a lifecycle-triggered refresh', () async {
      // 20:59 UTC is still 23:59 in Istanbul (UTC+3) — just before
      // midnight there, not just before midnight UTC.
      final beforeMidnight = await repository.getDailyGame(
        activeGameIdsInOrder: games,
        date: DateTime.utc(2025, 1, 2, 20, 59),
      );
      // 21:01 UTC is 00:01 the next day in Istanbul.
      final afterMidnight = await repository.getDailyGame(
        activeGameIdsInOrder: games,
        date: DateTime.utc(2025, 1, 2, 21, 1),
      );

      expect(beforeMidnight?.gameId, 'b');
      expect(afterMidnight?.gameId, 'c');
      expect(beforeMidnight?.date, isNot(afterMidnight?.date));
    });

    test('a query for "23:59 device-local, already past midnight in '
        'Istanbul" resolves to the Istanbul day, not the device day', () async {
      // 21:30 UTC is already 00:30 the next day in Istanbul (UTC+3).
      final selection = await repository.getDailyGame(
        activeGameIdsInOrder: games,
        date: DateTime.utc(2025, 1, 2, 21, 30),
      );
      expect(selection?.date, DateTime.utc(2025, 1, 3));
      expect(selection?.gameId, 'c');
    });
  });
}
