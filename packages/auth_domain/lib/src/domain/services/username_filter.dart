/// Extension point for reserved-word/profanity checks on a normalized
/// (lowercase, trimmed) username. Deliberately not a hardcoded production
/// content-moderation system (spec §11: "Do not hardcode a complete
/// profanity system. Create an extensible validation service.") — swap in
/// a real moderation-service-backed implementation later without touching
/// [UsernameValidator].
abstract interface class UsernameFilter {
  /// Returns `true` if [normalizedUsername] is allowed.
  bool isAllowed(String normalizedUsername);
}

/// Development-only [UsernameFilter] blocking a small fixed reserved list.
/// Not a production moderation system.
final class ReservedUsernameFilter implements UsernameFilter {
  const ReservedUsernameFilter({this.additionalReservedWords = const {}});

  static const Set<String> _defaultReserved = {
    'admin',
    'administrator',
    'moderator',
    'mod',
    'support',
    'help',
    'root',
    'system',
    'ucikibir',
    'üçikibir',
    '321oyun',
    'official',
  };

  final Set<String> additionalReservedWords;

  @override
  bool isAllowed(String normalizedUsername) {
    if (_defaultReserved.contains(normalizedUsername)) return false;
    if (additionalReservedWords.contains(normalizedUsername)) return false;
    return true;
  }
}
