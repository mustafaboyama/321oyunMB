import 'dart:math';

import 'package:equatable/equatable.dart';

/// A match's random seed. Every player in the same match must be given
/// the same [MatchSeed] so question selection/order is deterministic
/// across clients (spec §27: "deterministic question order").
final class MatchSeed extends Equatable {
  const MatchSeed(this.value);

  factory MatchSeed.generate() => MatchSeed(Random().nextInt(1 << 32));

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
