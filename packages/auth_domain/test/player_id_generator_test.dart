import 'dart:math';

import 'package:auth_domain/auth_domain.dart';
import 'package:shared_models/shared_models.dart';
import 'package:test/test.dart';

void main() {
  group('DevPlayerIdGenerator', () {
    test('generates a valid 10-digit PlayerId', () async {
      final generator = DevPlayerIdGenerator();
      final id = await generator.generate();
      expect(PlayerId.isValid(id.value), isTrue);
    });

    test(
      'never issues the same id twice, even with a low-entropy random source',
      () async {
        // A Random seeded with a fixed seed is deterministic but can still
        // repeat outputs across calls; this exercises the collision-retry
        // path rather than relying on true randomness to avoid collisions.
        final generator = DevPlayerIdGenerator(random: Random(1));
        final issued = <String>{};
        for (var i = 0; i < 100; i++) {
          final id = await generator.generate();
          expect(
            issued.add(id.value),
            isTrue,
            reason: 'id ${id.value} was issued twice',
          );
        }
      },
    );
  });
}
