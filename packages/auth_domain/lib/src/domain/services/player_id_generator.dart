import 'dart:math';

import 'package:shared_models/shared_models.dart';

/// Issues the public 10-digit [PlayerId]. In production this must be
/// backend-authoritative (see `docs/unresolved-decisions.md`) — the
/// interface exists so the app never depends on how uniqueness is
/// enforced.
abstract interface class PlayerIdGenerator {
  Future<PlayerId> generate();
}

/// Development-only generator with in-memory collision handling. Never
/// use in production — a real backend must generate and guarantee
/// uniqueness of player IDs server-side.
final class DevPlayerIdGenerator implements PlayerIdGenerator {
  DevPlayerIdGenerator({Random? random}) : _random = random ?? Random();

  static const int _maxAttempts = 50;

  final Random _random;
  final Set<String> _issued = {};

  @override
  Future<PlayerId> generate() async {
    for (var attempt = 0; attempt < _maxAttempts; attempt++) {
      final candidate = _randomDigits();
      if (_issued.add(candidate)) return PlayerId(candidate);
    }
    throw StateError(
      'DevPlayerIdGenerator exhausted $_maxAttempts attempts without a unique id',
    );
  }

  String _randomDigits() {
    final buffer = StringBuffer();
    for (var i = 0; i < 10; i++) {
      buffer.write(_random.nextInt(10));
    }
    return buffer.toString();
  }
}
