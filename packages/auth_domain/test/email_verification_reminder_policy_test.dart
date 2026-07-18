import 'package:auth_domain/auth_domain.dart';
import 'package:test/test.dart';

void main() {
  final now = DateTime(2026, 7, 17);

  group('EmailVerificationReminderPolicy', () {
    const policy = EmailVerificationReminderPolicy(
      dismissalCooldown: Duration(days: 7),
    );

    test('never shows once verified', () {
      expect(
        policy.shouldShow(isVerified: true, lastDismissedAt: null, now: now),
        isFalse,
      );
    });

    test('shows for an unverified user who has never dismissed it', () {
      expect(
        policy.shouldShow(isVerified: false, lastDismissedAt: null, now: now),
        isTrue,
      );
    });

    test('stays hidden within the dismissal cooldown', () {
      final dismissedAt = now.subtract(const Duration(days: 3));
      expect(
        policy.shouldShow(
          isVerified: false,
          lastDismissedAt: dismissedAt,
          now: now,
        ),
        isFalse,
      );
    });

    test('shows again once the cooldown elapses (not an infinite silence)', () {
      final dismissedAt = now.subtract(const Duration(days: 8));
      expect(
        policy.shouldShow(
          isVerified: false,
          lastDismissedAt: dismissedAt,
          now: now,
        ),
        isTrue,
      );
    });
  });
}
