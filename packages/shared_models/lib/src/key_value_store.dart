/// Minimal persistence abstraction so domain packages (auth session,
/// onboarding progress, tutorial completion, ...) can persist small values
/// without depending on Flutter or a specific storage plugin. The
/// consuming app supplies a concrete implementation (e.g. backed by
/// `shared_preferences`); [InMemoryKeyValueStore] is the default used by
/// mock repositories and tests, and does not survive a process restart.
abstract interface class KeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// Development/test-only [KeyValueStore]. Values are lost when the process
/// exits — never assume this persists across app restarts.
final class InMemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> _values = {};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _values.remove(key);
  }
}
