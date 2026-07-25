import 'dart:math';

import 'package:equatable/equatable.dart';

/// A match's random seed. Every player in the same match must be given
/// the same [MatchSeed] so question selection/order is deterministic
/// across clients (spec §27: "deterministic question order").
final class MatchSeed extends Equatable {
  const MatchSeed(this.value);

  // Not `1 << 32`: dart2js/DDC compile `int` shifts through JS's 32-bit
  // signed bitwise operators, where a shift amount of 32 wraps back to a
  // shift of 0 and yields 0 instead of 4294967296 — `Random.nextInt` then
  // throws `RangeError: max must be... was 0` on web only (caught via a
  // real browser run, not `flutter test`). `0x7FFFFFFF` is a plain
  // literal, immune to that shift-wraparound.
  factory MatchSeed.generate() => MatchSeed(Random().nextInt(0x7FFFFFFF));

  final int value;

  @override
  List<Object?> get props => [value];
}

/// Returns a new list with [items] shuffled deterministically from
/// [seed] — the same seed always produces the same order.
List<T> shuffledWithSeed<T>(List<T> items, MatchSeed seed) {
  final result = List<T>.of(items);
  result.shuffle(Random(seed.value));
  return result;
}

/// Picks one pseudo-random element deterministically from [seed],
/// optionally offset by [salt] so multiple independent picks from the
/// same seed don't all return the same index.
T pickWithSeed<T>(List<T> items, MatchSeed seed, {int salt = 0}) {
  final random = Random(seed.value + salt);
  return items[random.nextInt(items.length)];
}
