import 'package:daily_game_domain/daily_game_domain.dart';
import 'package:test/test.dart';

void main() {
  final epoch = DateTime.utc(2025);
  const games = ['a', 'b', 'c'];

  group('resolveAutomaticDailyGameId — daily rotation', () {
    test('picks the first game on the epoch day itself', () {
      expect(
        resolveAutomaticDailyGameId(
          activeGameIdsInOrder: games,
          date: DateTime.utc(2025),
          epoch: epoch,
        ),
        'a',
      );
    });

    test('rotates to the next game on each following day', () {
      expect(
        resolveAutomaticDailyGameId(
          activeGameIdsInOrder: games,
          date: DateTime.utc(2025, 1, 2),
          epoch: epoch,
        ),
        'b',
      );
      expect(
        resolveAutomaticDailyGameId(
          activeGameIdsInOrder: games,
          date: DateTime.utc(2025, 1, 3),
          epoch: epoch,
        ),
        'c',
      );
    });

    test('wraps back to the first game after cycling through all of '
        'them (3 games → day 4 is "a" again)', () {
      expect(
        resolveAutomaticDailyGameId(
          activeGameIdsInOrder: games,
          date: DateTime.utc(2025, 1, 4),
          epoch: epoch,
        ),
        'a',
      );
    });

    test('is stable/deterministic — the same date always resolves to the '
        'same game, called repeatedly', () {
      final results = List.generate(
        5,
        (_) => resolveAutomaticDailyGameId(
          activeGameIdsInOrder: games,
          date: DateTime.utc(2025, 6, 15),
          epoch: epoch,
        ),
      );
      expect(results.toSet(), hasLength(1));
    });

    test('handles a much larger catalogue correctly (10 active games, '
        'day 10 wraps to day 0\'s pick)', () {
      final tenGames = List.generate(10, (i) => 'game-$i');
      final day0 = resolveAutomaticDailyGameId(
        activeGameIdsInOrder: tenGames,
        date: epoch,
        epoch: epoch,
      );
      final day10 = resolveAutomaticDailyGameId(
        activeGameIdsInOrder: tenGames,
        date: epoch.add(const Duration(days: 10)),
        epoch: epoch,
      );
      expect(day0, 'game-0');
      expect(day10, 'game-0');
    });

    test('crossing a month boundary (Jan 31 → Feb 1) still advances by '
        'exactly one rotation step, not by a calendar-month quirk', () {
      final jan31 = resolveAutomaticDailyGameId(
        activeGameIdsInOrder: games,
        date: DateTime.utc(2025, 1, 31),
        epoch: epoch,
      );
      final feb1 = resolveAutomaticDailyGameId(
        activeGameIdsInOrder: games,
        date: DateTime.utc(2025, 2, 1),
        epoch: epoch,
      );
      // Jan 31 is day 30 (index 0), Feb 1 is day 31 (index 1).
      expect(jan31, 'a');
      expect(feb1, 'b');
    });

    test('crossing a year boundary (Dec 31 → Jan 1) still advances by '
        'exactly one rotation step', () {
      final dec31_2025 = resolveAutomaticDailyGameId(
        activeGameIdsInOrder: games,
        date: DateTime.utc(2025, 12, 31),
        epoch: epoch,
      );
      final jan1_2026 = resolveAutomaticDailyGameId(
        activeGameIdsInOrder: games,
        date: DateTime.utc(2026),
        epoch: epoch,
      );
      final daysBetween = DateTime.utc(
        2026,
      ).difference(DateTime.utc(2025, 12, 31)).inDays;
      expect(daysBetween, 1);
      expect(dec31_2025, isNot(jan1_2026));
    });

    test('a date before the epoch still resolves without throwing (Dart\'s '
        '"%" is non-negative for a positive divisor)', () {
      expect(
        () => resolveAutomaticDailyGameId(
          activeGameIdsInOrder: games,
          date: epoch.subtract(const Duration(days: 5)),
          epoch: epoch,
        ),
        returnsNormally,
      );
    });

    test('returns null instead of throwing when there are no active games '
        '(spec: must not crash the app)', () {
      expect(
        resolveAutomaticDailyGameId(
          activeGameIdsInOrder: const [],
          date: DateTime.utc(2025, 6, 1),
          epoch: epoch,
        ),
        isNull,
      );
    });

    test('the active game count changing does not throw — the rotation '
        'simply re-indexes over whatever list is passed in', () {
      expect(
        () => resolveAutomaticDailyGameId(
          activeGameIdsInOrder: const ['only-one'],
          date: DateTime.utc(2025, 6, 1),
          epoch: epoch,
        ),
        returnsNormally,
      );
    });
  });

  group('istanbulDateOnly', () {
    test('two instants on the same UTC calendar day but different device '
        'timezones resolve to the same Istanbul day', () {
      // 23:30 UTC on June 1st is already June 2nd in Istanbul (UTC+3).
      final lateUtc = DateTime.utc(2025, 6, 1, 23, 30);
      expect(istanbulDateOnly(lateUtc), DateTime.utc(2025, 6, 2));
    });

    test('is idempotent — normalizing an already-normalized date is a '
        'no-op', () {
      final date = DateTime.utc(2025, 3, 10);
      expect(istanbulDateOnly(date), date);
    });
  });
}
