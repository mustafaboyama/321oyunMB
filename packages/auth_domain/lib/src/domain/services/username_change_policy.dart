/// Configurable cooldown between username changes (spec §11: "Username
/// change policy must be configurable"). Default matches the spec's
/// 30-day example but is not hardcoded into [UsernameValidator].
final class UsernameChangePolicy {
  const UsernameChangePolicy({this.cooldown = const Duration(days: 30)});

  final Duration cooldown;

  bool canChangeNow({required DateTime? lastChangedAt, required DateTime now}) {
    if (lastChangedAt == null) return true;
    return now.difference(lastChangedAt) >= cooldown;
  }

  /// `null` if a change is allowed right now.
  DateTime? nextAllowedChangeAt({required DateTime? lastChangedAt}) {
    if (lastChangedAt == null) return null;
    return lastChangedAt.add(cooldown);
  }
}
