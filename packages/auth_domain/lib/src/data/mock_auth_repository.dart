import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:shared_models/shared_models.dart';

import '../domain/entities/auth_result.dart';
import '../domain/entities/auth_session.dart';
import '../domain/entities/auth_user.dart';
import '../domain/entities/marketing_consent.dart';
import '../domain/entities/registration_profile.dart';
import '../domain/exceptions/auth_repository_exception.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/services/player_id_generator.dart';
import '../domain/services/username_validator.dart';
import 'auth_user_codec.dart';

/// DEVELOPMENT-ONLY in-memory implementation of [AuthRepository]. There is
/// no real backend, no real password hashing, no real OAuth round trip,
/// and no server-side session validation behind this class — see
/// `docs/authentication.md`. Do not use in production.
///
/// ## Session persistence model
///
/// Two [KeyValueStore]s back this class, chosen per sign-in by the
/// caller-supplied `rememberMe` flag (see [signInWithIdentifier]):
///
/// - [persistentSessionStorage] — expected to be backed by the platform's
///   secure storage (iOS Keychain / Android Keystore) by the app layer,
///   never `shared_preferences`. Holds "remember me" sessions, which
///   survive an app restart, and the biometric-login-enabled flag.
/// - [transientSessionStorage] — in-memory only by default, so it never
///   survives a process restart. Holds guest sessions and sign-ins where
///   the user did not choose "remember me": those must require signing in
///   again once the app is fully closed.
///
/// Neither store is ever given a plaintext password — passwords only ever
/// live in [_passwordsByEmail], an in-memory map that is never persisted.
/// What *is* persisted is a random opaque `sessionToken` alongside the
/// user record: this plays the role "access token" would in a real
/// backend (see `docs/authentication.md`) — biometric sign-in
/// (`signInWithBiometrics`) works by reading this token back out of secure
/// storage after a successful OS biometric prompt, never by re-checking a
/// password.
final class MockAuthRepository implements AuthRepository {
  MockAuthRepository({
    required KeyValueStore persistentSessionStorage,
    KeyValueStore? transientSessionStorage,
    UsernameValidator? usernameValidator,
    PlayerIdGenerator? playerIdGenerator,
    Random? random,
    this.googleSignInConfigured = false,
    this.appleSignInConfigured = false,
  }) : _persistentStorage = persistentSessionStorage,
       _transientStorage = transientSessionStorage ?? InMemoryKeyValueStore(),
       _usernameValidator = usernameValidator ?? const UsernameValidator(),
       _playerIdGenerator = playerIdGenerator ?? DevPlayerIdGenerator(),
       _random = random ?? Random() {
    // Kicked off once, eagerly, so every method awaits the same cached
    // Future rather than racing a lazily-started restoration.
    _restoreFuture = _restore();
  }

  static const String _secureSessionKey = 'auth_domain.secure_session.v1';
  static const String _biometricEnabledKey = 'auth_domain.biometric_enabled.v1';
  static const String _transientSessionKey = 'auth_domain.transient_session.v1';

  static const Duration _rememberedSessionTtl = Duration(days: 30);
  static const Duration _shortSessionTtl = Duration(minutes: 30);

  /// `false` by default (no client ID configured for this build — see
  /// `EnvConfig.googleOauthClientId`/`appleSignInServiceId`) so
  /// [signInWithGoogle]/[signInWithApple] throw a [ConfigurationFailure]
  /// instead of silently faking a successful sign-in. The app's
  /// composition root passes `true` only once a real provider is wired.
  final bool googleSignInConfigured;
  final bool appleSignInConfigured;

  final KeyValueStore _persistentStorage;
  final KeyValueStore _transientStorage;
  final UsernameValidator _usernameValidator;
  final PlayerIdGenerator _playerIdGenerator;
  final Random _random;

  final StreamController<AuthSession> _sessionController =
      StreamController<AuthSession>.broadcast();

  AuthSession _current = const AuthSession.unauthenticated();
  late final Future<void> _restoreFuture;

  final Map<String, AuthUser> _usersByNormalizedUsername = {};
  final Map<String, AuthUser> _usersByEmail = {};
  final Map<String, String> _passwordsByEmail = {};
  final Map<String, bool> _socialProfileCompletedByProvider = {};

  /// Subscribes to the underlying broadcast controller synchronously (so
  /// no session change is ever missed while restoration is pending), then
  /// separately seeds the current/restored value as the first event *only
  /// if* no real event has arrived first — avoiding both lost events and
  /// a stale-after-fresh ordering bug.
  @override
  Stream<AuthSession> observeSession() {
    final proxy = StreamController<AuthSession>.broadcast();
    var seeded = false;

    final subscription = _sessionController.stream.listen((session) {
      seeded = true;
      proxy.add(session);
    });

    unawaited(
      _restoreFuture.then((_) {
        if (!seeded) {
          seeded = true;
          proxy.add(_current);
        }
      }),
    );

    proxy.onCancel = subscription.cancel;
    return proxy.stream;
  }

  @override
  Future<AuthResult> registerWithEmail({
    required String email,
    required String password,
    required RegistrationProfile profile,
  }) async {
    await _restoreFuture;

    final normalizedUsername = _usernameValidator.normalize(profile.username);
    final formatError = _usernameValidator.validate(profile.username);
    if (formatError != null) {
      throw AuthRepositoryException(
        ValidationFailure(
          message: 'Invalid username: ${formatError.name}',
          fieldErrors: {'username': formatError.name},
        ),
      );
    }
    if (_usersByNormalizedUsername.containsKey(normalizedUsername)) {
      throw const AuthRepositoryException(
        ConflictFailure(message: 'Username already taken', field: 'username'),
      );
    }

    final normalizedEmail = profile.email.trim().toLowerCase();
    if (_usersByEmail.containsKey(normalizedEmail)) {
      throw const AuthRepositoryException(
        ConflictFailure(message: 'Email already registered', field: 'email'),
      );
    }

    if (profile.password != profile.passwordConfirmation) {
      throw const AuthRepositoryException(
        ValidationFailure(
          message: 'Passwords do not match',
          fieldErrors: {'passwordConfirmation': 'mismatch'},
        ),
      );
    }
    if (profile.password.length < 8) {
      throw const AuthRepositoryException(
        ValidationFailure(
          message: 'Password too short',
          fieldErrors: {'password': 'tooShort'},
        ),
      );
    }
    if (!profile.acceptedTermsOfService) {
      throw const AuthRepositoryException(
        ValidationFailure(
          message: 'Terms of service not accepted',
          fieldErrors: {'terms': 'required'},
        ),
      );
    }
    if (!profile.acknowledgedPrivacyPolicy) {
      throw const AuthRepositoryException(
        ValidationFailure(
          message: 'Privacy policy not acknowledged',
          fieldErrors: {'privacy': 'required'},
        ),
      );
    }
    final now = DateTime.now();

    final playerId = await _playerIdGenerator.generate();
    final user = AuthUser(
      internalId: InternalId(_generateOpaqueId()),
      playerId: playerId,
      username: normalizedUsername,
      displayName: profile.displayName,
      email: normalizedEmail,
      emailVerified: false,
      dateOfBirth: profile.dateOfBirth,
      countryCode: profile.countryCode,
      preferredLocale: LocaleTag('en'),
      marketingConsent: profile.marketingConsent,
      createdAt: now,
      consentVersion: profile.consentVersion,
      acceptedAt: profile.acceptedAt ?? now,
    );

    _usersByNormalizedUsername[normalizedUsername] = user;
    _usersByEmail[normalizedEmail] = user;
    _passwordsByEmail[normalizedEmail] = profile.password;

    // A freshly created account has nothing to "not remember" — there is
    // no prior device state to be more cautious about, so it behaves like
    // a remember-me sign-in until the user explicitly signs out.
    return _completeSignIn(
      user,
      requiresProfileCompletion: false,
      rememberMe: true,
    );
  }

  @override
  Future<bool> isUsernameAvailable(String username) async {
    await _restoreFuture;
    if (_usernameValidator.validate(username) != null) return false;
    final normalized = _usernameValidator.normalize(username);
    return !_usersByNormalizedUsername.containsKey(normalized);
  }

  @override
  Future<AuthResult> signInWithIdentifier({
    required String identifier,
    required String password,
    bool rememberMe = false,
  }) async {
    await _restoreFuture;

    final trimmed = identifier.trim();
    final user = trimmed.contains('@')
        ? _usersByEmail[trimmed.toLowerCase()]
        : _usersByNormalizedUsername[_usernameValidator.normalize(trimmed)];

    if (user == null || _passwordsByEmail[user.email] != password) {
      throw const AuthRepositoryException(
        AuthFailure(message: 'Invalid identifier or password'),
      );
    }

    return _completeSignIn(
      user,
      requiresProfileCompletion: false,
      rememberMe: rememberMe,
    );
  }

  @override
  Future<AuthResult> signInWithGoogle() =>
      _signInWithSocialProvider('google', configured: googleSignInConfigured);

  @override
  Future<AuthResult> signInWithApple() =>
      _signInWithSocialProvider('apple', configured: appleSignInConfigured);

  Future<AuthResult> _signInWithSocialProvider(
    String provider, {
    required bool configured,
  }) async {
    await _restoreFuture;

    if (!configured) {
      // Spec: an unconfigured social provider must show a controlled
      // error, never fabricate a successful session — see
      // `docs/authentication.md`.
      throw AuthRepositoryException(
        ConfigurationFailure(
          message:
              '$provider sign-in has no client ID configured for '
              'this build',
        ),
      );
    }

    final normalizedEmail = '$provider-demo-user@mock.local';
    var user = _usersByEmail[normalizedEmail];
    final alreadyCompleted =
        _socialProfileCompletedByProvider[provider] ?? false;

    if (user == null) {
      final playerId = await _playerIdGenerator.generate();
      user = AuthUser(
        internalId: InternalId(_generateOpaqueId()),
        playerId: playerId,
        username: '${provider}user${playerId.value.substring(0, 4)}',
        displayName:
            '${provider[0].toUpperCase()}${provider.substring(1)} User',
        email: normalizedEmail,
        emailVerified: true,
        countryCode: CountryCode('US'),
        preferredLocale: LocaleTag('en'),
        marketingConsent: MarketingConsent.deny,
        createdAt: DateTime.now(),
      );
      _usersByNormalizedUsername[user.username] = user;
      _usersByEmail[normalizedEmail] = user;
    }

    return _completeSignIn(
      user,
      requiresProfileCompletion: !alreadyCompleted,
      rememberMe: true,
    );
  }

  @override
  Future<AuthResult> continueAsGuest() async {
    await _restoreFuture;
    // Deliberately does not touch `_persistentStorage`: a guest browsing
    // session must never clear out a dormant "remember me" session sitting
    // in secure storage from a previous sign-in on this device (that's
    // exactly the case `hasRememberedSession`/biometric quick sign-in on
    // the login screen exists for).
    const session = AuthSession.guest();
    await _transientStorage.write(
      _transientSessionKey,
      jsonEncode({'type': 'guest'}),
    );
    _current = session;
    _sessionController.add(session);
    return const AuthResult(session: session);
  }

  @override
  Future<void> linkGoogleAccount() async {
    _socialProfileCompletedByProvider['google'] = true;
  }

  @override
  Future<void> linkAppleAccount() async {
    _socialProfileCompletedByProvider['apple'] = true;
  }

  @override
  Future<void> resendVerificationEmail() async {
    await _restoreFuture;
    if (_current is! AuthenticatedSession) {
      throw const AuthRepositoryException(
        AuthorizationFailure(message: 'No authenticated session'),
      );
    }
    // Development-only: nothing is actually sent.
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    // Deliberately does not reveal whether the email exists.
  }

  @override
  Future<void> signOut() async {
    await _restoreFuture;
    await _persistentStorage.delete(_secureSessionKey);
    await _persistentStorage.delete(_biometricEnabledKey);
    await _transientStorage.delete(_transientSessionKey);
    const session = AuthSession.unauthenticated();
    _current = session;
    _sessionController.add(session);
  }

  @override
  Future<void> signOutAllDevices() async {
    // Single-device mock: identical to signOut(). A real backend would
    // revoke every refresh token for this user.
    await signOut();
  }

  @override
  Future<bool> hasRememberedSession() async {
    await _restoreFuture;
    return (await _readValidSecureEnvelope()) != null;
  }

  @override
  Future<bool> isBiometricLoginEnabled() async {
    await _restoreFuture;
    final flag = await _persistentStorage.read(_biometricEnabledKey);
    if (flag != 'true') return false;
    // Self-healing: a stale flag left over from an expired/cleared
    // session reports as disabled rather than dangling.
    return (await _readValidSecureEnvelope()) != null;
  }

  @override
  Future<void> setBiometricLoginEnabled(bool enabled) async {
    await _restoreFuture;
    if (enabled && (await _readValidSecureEnvelope()) == null) {
      throw const AuthRepositoryException(
        ValidationFailure(
          message: 'Biometric login requires an existing remembered session',
        ),
      );
    }
    await _persistentStorage.write(_biometricEnabledKey, enabled.toString());
  }

  @override
  Future<AuthResult> signInWithBiometrics() async {
    await _restoreFuture;
    if (!(await isBiometricLoginEnabled())) {
      throw const AuthRepositoryException(
        AuthFailure(message: 'Biometric sign-in is not enabled'),
      );
    }
    final envelope = await _readValidSecureEnvelope();
    if (envelope == null) {
      throw const AuthRepositoryException(
        AuthFailure(message: 'No valid remembered session to unlock'),
      );
    }

    final user = authUserFromJson(envelope['user'] as Map<String, dynamic>);
    _usersByNormalizedUsername[user.username] = user;
    _usersByEmail[user.email] = user;

    // Sliding expiry: a successful biometric unlock is itself evidence
    // this is still the device owner, so it extends the remembered
    // session rather than leaving the original sign-in's expiry ticking
    // down regardless of ongoing use.
    return _completeSignIn(
      user,
      requiresProfileCompletion:
          envelope['requiresProfileCompletion'] as bool? ?? false,
      rememberMe: true,
    );
  }

  Future<AuthResult> _completeSignIn(
    AuthUser user, {
    required bool requiresProfileCompletion,
    required bool rememberMe,
  }) async {
    final session = AuthSession.authenticated(
      user: user,
      requiresProfileCompletion: requiresProfileCompletion,
    );

    if (rememberMe) {
      final envelope = {
        'type': 'authenticated',
        'user': authUserToJson(user),
        'requiresProfileCompletion': requiresProfileCompletion,
        'sessionToken': _generateOpaqueId(),
        'expiresAt': DateTime.now()
            .add(_rememberedSessionTtl)
            .toIso8601String(),
      };
      await _persistentStorage.write(_secureSessionKey, jsonEncode(envelope));
      await _transientStorage.delete(_transientSessionKey);
    } else {
      // Explicitly declining "remember me" clears any previously
      // remembered session/biometric link on this device too — the user
      // is signalling they don't want this device to keep recognizing
      // them, so a stale secure entry from an earlier sign-in must not
      // silently persist.
      await _persistentStorage.delete(_secureSessionKey);
      await _persistentStorage.delete(_biometricEnabledKey);
      final envelope = {
        'type': 'authenticated',
        'user': authUserToJson(user),
        'requiresProfileCompletion': requiresProfileCompletion,
        'expiresAt': DateTime.now().add(_shortSessionTtl).toIso8601String(),
      };
      await _transientStorage.write(_transientSessionKey, jsonEncode(envelope));
    }

    _current = session;
    _sessionController.add(session);
    return AuthResult(session: session);
  }

  /// Reads and validates the persistent-store session envelope: returns
  /// `null` (after deleting it, along with any biometric flag pointing at
  /// it) if it's missing, malformed, or past its `expiresAt`.
  Future<Map<String, dynamic>?> _readValidSecureEnvelope() async {
    final raw = await _persistentStorage.read(_secureSessionKey);
    if (raw == null) return null;

    Map<String, dynamic> envelope;
    try {
      envelope = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      await _persistentStorage.delete(_secureSessionKey);
      await _persistentStorage.delete(_biometricEnabledKey);
      return null;
    }

    final expiresAt = DateTime.tryParse(envelope['expiresAt'] as String? ?? '');
    if (expiresAt == null || !expiresAt.isAfter(DateTime.now())) {
      await _persistentStorage.delete(_secureSessionKey);
      await _persistentStorage.delete(_biometricEnabledKey);
      return null;
    }
    return envelope;
  }

  Future<void> _restore() async {
    final secureEnvelope = await _readValidSecureEnvelope();
    if (secureEnvelope != null) {
      final user = authUserFromJson(
        secureEnvelope['user'] as Map<String, dynamic>,
      );
      _usersByNormalizedUsername[user.username] = user;
      _usersByEmail[user.email] = user;
      _current = AuthSession.authenticated(
        user: user,
        requiresProfileCompletion:
            secureEnvelope['requiresProfileCompletion'] as bool? ?? false,
      );
      return;
    }

    final transientRaw = await _transientStorage.read(_transientSessionKey);
    if (transientRaw == null) return;

    try {
      final json = jsonDecode(transientRaw) as Map<String, dynamic>;
      switch (json['type']) {
        case 'guest':
          _current = const AuthSession.guest();
        case 'authenticated':
          final expiresAt = DateTime.tryParse(
            json['expiresAt'] as String? ?? '',
          );
          if (expiresAt == null || !expiresAt.isAfter(DateTime.now())) {
            await _transientStorage.delete(_transientSessionKey);
            return;
          }
          final user = authUserFromJson(json['user'] as Map<String, dynamic>);
          _usersByNormalizedUsername[user.username] = user;
          _usersByEmail[user.email] = user;
          _current = AuthSession.authenticated(
            user: user,
            requiresProfileCompletion:
                json['requiresProfileCompletion'] as bool? ?? false,
          );
        default:
          _current = const AuthSession.unauthenticated();
      }
    } catch (_) {
      _current = const AuthSession.unauthenticated();
    }
  }

  String _generateOpaqueId() {
    final timestamp = DateTime.now().microsecondsSinceEpoch.toRadixString(16);
    // Not `1 << 32`: dart2js/DDC compile `int` shifts through JS's 32-bit
    // signed bitwise operators, where a shift amount of 32 wraps back to a
    // shift of 0 and yields 0 instead of 4294967296 — `Random.nextInt`
    // then throws `RangeError: max must be... was 0` on web only (caught
    // via a real browser run, not `flutter test`). `0x7FFFFFFF` is a
    // plain literal, immune to that shift-wraparound, and still gives
    // plenty of entropy for a mock/dev id or session-token suffix.
    final suffix = _random
        .nextInt(0x7FFFFFFF)
        .toRadixString(16)
        .padLeft(8, '0');
    return '$timestamp-$suffix';
  }
}
