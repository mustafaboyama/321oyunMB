import 'package:auth_domain/auth_domain.dart';
import 'package:test/test.dart';

void main() {
  final now = DateTime(2026, 7, 17);

  group('isPlausibleDateOfBirth', () {
    const policy = AgePolicy();

    test('rejects a date of birth in the future', () {
      expect(policy.isPlausibleDateOfBirth(DateTime(2027), now: now), isFalse);
    });

    test('rejects an implausibly old date of birth', () {
      expect(policy.isPlausibleDateOfBirth(DateTime(1800), now: now), isFalse);
    });

    test('accepts a normal date of birth', () {
      expect(
        policy.isPlausibleDateOfBirth(DateTime(1995, 5, 20), now: now),
        isTrue,
      );
    });
  });

  group('meetsMinimumAge', () {
    test('always true when no minimum age has been decided', () {
      const policy = AgePolicy();
      expect(policy.meetsMinimumAge(DateTime(2025, 1, 1), now: now), isTrue);
    });

    test('enforces a configured minimum age', () {
      const policy = AgePolicy(minimumAge: 13);
      expect(policy.meetsMinimumAge(DateTime(2015, 7, 18), now: now), isFalse);
      expect(policy.meetsMinimumAge(DateTime(2013, 7, 16), now: now), isTrue);
    });

    test('birthday not yet reached this year is not counted', () {
      const policy = AgePolicy(minimumAge: 13);
      // Turns 13 on 2026-08-01, one day before `now` is 2026-07-17: still 12.
      expect(policy.meetsMinimumAge(DateTime(2013, 8, 1), now: now), isFalse);
    });
  });
}
