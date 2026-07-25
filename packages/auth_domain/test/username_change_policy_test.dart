import 'package:auth_domain/auth_domain.dart';
import 'package:test/test.dart';

void main() {
  final now = DateTime(2026, 7, 17);

  group('UsernameChangePolicy', () {
    test('allows the first change when there is no history', () {
      const policy = UsernameChangePolicy();
      expect(policy.canChangeNow(lastChangedAt: null, now: now), isTrue);
    });

    test('blocks a change within the cooldown window', () {
      const policy = UsernameChangePolicy(cooldown: Duration(days: 30));
      final lastChanged = now.subtract(const Duration(days: 10));
      expect(
        policy.canChangeNow(lastChangedAt: lastChanged, now: now),
        isFalse,
      );
    });

    test('allows a change once the cooldown has elapsed', () {
      const policy = UsernameChangePolicy(cooldown: Duration(days: 30));
      final lastChanged = now.subtract(const Duration(days: 31));
      expect(policy.canChangeNow(lastChangedAt: lastChanged, now: now), isTrue);
    });

    test('cooldown length is configurable', () {
      const policy = UsernameChangePolicy(cooldown: Duration(days: 7));
      final lastChanged = now.subtract(const Duration(days: 8));
      expect(policy.canChangeNow(lastChangedAt: lastChanged, now: now), isTrue);
    });

    test('nextAllowedChangeAt is null when a change is allowed now', () {
      const policy = UsernameChangePolicy();
      expect(policy.nextAllowedChangeAt(lastChangedAt: null), isNull);
    });
  });
}
