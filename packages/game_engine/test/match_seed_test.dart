import 'package:game_engine/game_engine.dart';
import 'package:test/test.dart';

void main() {
  group('shuffledWithSeed', () {
    test('the same seed always produces the same order', () {
      const seed = MatchSeed(42);
      final first = shuffledWithSeed(['a', 'b', 'c', 'd', 'e'], seed);
      final second = shuffledWithSeed(['a', 'b', 'c', 'd', 'e'], seed);
      expect(first, second);
    });

    test('different seeds can produce different orders', () {
      final resultA = shuffledWithSeed([
        'a',
        'b',
        'c',
        'd',
        'e',
      ], const MatchSeed(1));
      final resultB = shuffledWithSeed([
        'a',
        'b',
        'c',
        'd',
        'e',
      ], const MatchSeed(2));
      expect(resultA, isNot(resultB));
    });

    test('does not mutate the original list', () {
      final original = ['a', 'b', 'c'];
      shuffledWithSeed(original, const MatchSeed(7));
      expect(original, ['a', 'b', 'c']);
    });
  });

  group('pickWithSeed', () {
    test('is deterministic for the same seed and salt', () {
      final items = ['a', 'b', 'c', 'd'];
      const seed = MatchSeed(99);
      expect(
        pickWithSeed(items, seed, salt: 3),
        pickWithSeed(items, seed, salt: 3),
      );
    });

    test('a different salt can pick a different item from the same seed', () {
      final items = List.generate(20, (i) => 'item-$i');
      const seed = MatchSeed(5);
      final picks = List.generate(
        10,
        (salt) => pickWithSeed(items, seed, salt: salt),
      );
      expect(picks.toSet().length, greaterThan(1));
    });
  });
}
