/// Governs when the dismissible verification reminder (spec §13) re-shows
/// after the user dismisses it, so dismissing it once does not create an
/// "infinite notification loop" but also isn't silenced forever.
final class EmailVerificationReminderPolicy {
  const EmailVerificationReminderPolicy({
    this.dismissalCooldown = const Duration(days: 7),
  });

  final Duration dismissalCooldown;

  bool shouldShow({
    required bool isVerified,
    required DateTime? lastDismissedAt,
    required DateTime now,
  }) {
    if (isVerified) return false;
    if (lastDismissedAt == null) return true;
    return now.difference(lastDismissedAt) >= dismissalCooldown;
  }
}
