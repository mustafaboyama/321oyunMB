import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_models/shared_models.dart';

/// The concrete [KeyValueStore] backing "remember me" sessions and the
/// biometric-login flag — backed by the platform's secure storage (iOS
/// Keychain, Android Keystore/EncryptedSharedPreferences) instead of
/// plain `shared_preferences`, so a persisted session is never sitting in
/// a plaintext prefs file on disk (see `docs/security.md`). This is the
/// only place `flutter_secure_storage` is referenced (spec/`docs/architecture.md`
/// §4: provider adapters live in the app, never in a domain package).
///
/// Web has no OS-level Keychain/Keystore equivalent — `flutter_secure_storage`
/// falls back to browser storage there, which is a platform limitation,
/// not a gap in this class.
final class SecureKeyValueStore implements KeyValueStore {
  const SecureKeyValueStore(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}
