import 'package:shared_models/shared_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The concrete [KeyValueStore] used by the real app — every domain
/// package's mock repositories are storage-agnostic, and this is the
/// only place `shared_preferences` is referenced (see
/// `docs/architecture.md` §4: provider adapters live in the app, never in
/// a domain package).
final class SharedPreferencesKeyValueStore implements KeyValueStore {
  const SharedPreferencesKeyValueStore(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<String?> read(String key) async => _prefs.getString(key);

  @override
  Future<void> write(String key, String value) => _prefs.setString(key, value);

  @override
  Future<void> delete(String key) => _prefs.remove(key);
}
