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
import '../domain/services/age_policy.dart';
import '../domain/services/player_id_generator.dart';
import '../domain/services/username_validator.dart';
import 'auth_user_codec.dart';

/// DEVELOPMENT-ONLY in-memory implementation of [AuthRepository]. There is
/// no real backend, no real password hashing, no real OAuth round trip,
/// and no server-side session validation behind this class — see
/// `docs/authentication.md`. Do not use in production.
final class MockAuthRepository implements AuthRepository {
  MockAuthRepository({
    required KeyValueStore sessionStorage,
    UsernameValidator? usernameValidator,
    PlayerIdGenerator? playerIdGenerator,
    AgePolicy? agePolicy,
    Random? random,
  }) : _sessionStorage = sessionStorage, // ignore: prefer_initializing_formals
       _usernameValidator = usernameValidator ?? const UsernameValidator(),
       _playerIdGenerator = playerIdGenerator ?? DevPlayerIdGenerator(),
       _agePolicy = agePolicy ?? const AgePolicy(),
       _random = random ?? Random() {
    // Kicked off once, eagerly, so every method awaits the same cached
    // Future rather than racing a lazily-started restoration.
    _restoreFuture = _restore();
  }

  static const String _sessionStorageKey = 'auth_domain.session.v1';

  final KeyValueStore _sessionStorage;
  final UsernameValidator _usernameValidator;
  final PlayerIdGenerator _playerIdGenerator;
  final AgePolicy _agePolicy;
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
        ConflictFailure(message: 'Username already taken'),
      );
    }

    final normalizedEmail = profile.email.trim().toLowerCase();
    if (_usersByEmail.containsKey(normalizedEmail)) {
      throw const AuthRepositoryException(
        ConflictFailure(message: 'Email already registered'),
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
    if (!_agePolicy.isPlausibleDateOfBirth(profile.dateOfBirth, now: now)) {
      throw const AuthRepositoryException(
        ValidationFailure(
          message: 'Invalid date of birth',
          fieldErrors: {'dateOfBirth': 'invalid'},
        ),
      );
    }

    final playerId = await _playerIdGenerator.generate();
    final user = AuthUser(
      internalId: InternalId(_generateInternalId()),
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
    );

    _usersByNormalizedUsername[normalizedUsername] = user;
    _usersByEmail[normalizedEmail] = user;
    _passwordsByEmail[normalizedEmail] = profile.password;

    return _setAuthenticated(user, requiresProfileCompletion: false);
  }

  @override
  Future<AuthResult> signInWithIdentifier({
    required String identifier,
    required String password,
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

    return _setAuthenticated(user, requiresProfileCompletion: false);
  }

  @override
  Future<AuthResult> signInWithGoogle() => _signInWithSocialProvider('google');

  @override
  Future<AuthResult> signInWithApple() => _signInWithSocialProvider('apple');

  Future<AuthResult> _signInWithSocialProvider(String provider) async {
    await _restoreFuture;

    final normalizedEmail = '$provider-demo-user@mock.local';
    var user = _usersByEmail[normalizedEmail];
    final alreadyCompleted =
        _socialProfileCompletedByProvider[provider] ?? false;

    if (user == null) {
      final playerId = await _playerIdGenerator.generate();
      user = AuthUser(
        internalId: InternalId(_generateInternalId()),
        playerId: playerId,
        username: '${provider}user${playerId.value.substring(0, 4)}',
        displayName:
            '${provider[0].toUpperCase()}${provider.substring(1)} User',
        email: normalizedEmail,
        emailVerified: true,
        dateOfBirth: DateTime(2000, 1, 1),
        countryCode: CountryCode('US'),
        preferredLocale: LocaleTag('en'),
        marketingConsent: MarketingConsent.deny,
        createdAt: DateTime.now(),
      );
      _usersByNormalizedUsername[user.username] = user;
      _usersByEmail[normalizedEmail] = user;
    }

    return _setAuthenticated(
      user,
      requiresProfileCompletion: !alreadyCompleted,
    );
  }

  @override
  Future<AuthResult> continueAsGuest() async {
    await _restoreFuture;
    return _setSession(const AuthSession.guest());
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
    await _setSession(const AuthSession.unauthenticated());
  }

  @override
  Future<void> signOutAllDevices() async {
    // Single-device mock: identical to signOut(). A real backend would
    // revoke every refresh token for this user.
    await signOut();
  }

  Future<AuthResult> _setAuthenticated(
    AuthUser user, {
    required bool requiresProfileCompletion,
  }) {
    return _setSession(
      AuthSession.authenticated(
        user: user,
        requiresProfileCompletion: requiresProfileCompletion,
      ),
    );
  }

  Future<AuthResult> _setSession(AuthSession session) async {
    _current = session;
    await _persist(session);
    _sessionController.add(session);
    return AuthResult(session: session);
  }

  Future<void> _restore() async {
    final raw = await _sessionStorage.read(_sessionStorageKey);
    if (raw == null) return;

    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      switch (json['type']) {
        case 'guest':
          _current = const AuthSession.guest();
        case 'authenticated':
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

  Future<void> _persist(AuthSession session) {
    final json = switch (session) {
      GuestSession() => {'type': 'guest'},
      AuthenticatedSession(:final user, :final requiresProfileCompletion) => {
        'type': 'authenticated',
        'user': authUserToJson(user),
        'requiresProfileCompletion': requiresProfileCompletion,
      },
      UnauthenticatedSession() => {'type': 'unauthenticated'},
    };
    return _sessionStorage.write(_sessionStorageKey, jsonEncode(json));
  }

  String _generateInternalId() {
    final timestamp = DateTime.now().microsecondsSinceEpoch.toRadixString(16);
    final suffix = _random.nextInt(1 << 32).toRadixString(16).padLeft(8, '0');
    return '$timestamp-$suffix';
  }
}
