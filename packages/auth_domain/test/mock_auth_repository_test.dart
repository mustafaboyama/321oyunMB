import 'package:auth_domain/auth_domain.dart';
import 'package:shared_models/shared_models.dart';
import 'package:test/test.dart';

RegistrationProfile _validProfile({
  String username = 'mustafa.boyama',
  String email = 'mustafa@example.com',
}) {
  return RegistrationProfile(
    email: email,
    password: 'correct-horse',
    passwordConfirmation: 'correct-horse',
    username: username,
    displayName: 'Mustafa Boyama',
    // Deliberately omitted (defaults to null): registration no longer
    // collects a date of birth.
    countryCode: CountryCode('TR'),
    acceptedTermsOfService: true,
    acknowledgedPrivacyPolicy: true,
    marketingConsent: MarketingConsent.deny,
  );
}

void main() {
  group('registerWithEmail', () {
    test('creates an authenticated session on success', () async {
      final repository = MockAuthRepository(
        persistentSessionStorage: InMemoryKeyValueStore(),
      );
      final profile = _validProfile();

      final result = await repository.registerWithEmail(
        email: profile.email,
        password: profile.password,
        profile: profile,
      );

      final session = result.session;
      expect(session, isA<AuthenticatedSession>());
      final user = (session as AuthenticatedSession).user;
      expect(user.username, 'mustafa.boyama');
      expect(user.emailVerified, isFalse);
      expect(PlayerId.isValid(user.playerId.value), isTrue);
    });

    test(
      'registration is possible even when marketing consent is denied',
      () async {
        final repository = MockAuthRepository(
          persistentSessionStorage: InMemoryKeyValueStore(),
        );
        final profile = _validProfile();

        final result = await repository.registerWithEmail(
          email: profile.email,
          password: profile.password,
          profile: profile,
        );

        expect(result.session, isA<AuthenticatedSession>());
      },
    );

    test('rejects a duplicate username (case-insensitive)', () async {
      final repository = MockAuthRepository(
        persistentSessionStorage: InMemoryKeyValueStore(),
      );
      final first = _validProfile();
      await repository.registerWithEmail(
        email: first.email,
        password: first.password,
        profile: first,
      );

      final second = _validProfile(
        username: 'Mustafa.Boyama',
        email: 'other@example.com',
      );

      try {
        await repository.registerWithEmail(
          email: second.email,
          password: second.password,
          profile: second,
        );
        fail('expected AuthRepositoryException');
      } on AuthRepositoryException catch (e) {
        final failure = e.failure;
        expect(failure, isA<ConflictFailure>());
        expect((failure as ConflictFailure).field, 'username');
      }
    });

    test(
      'rejects a duplicate email (case- and whitespace-insensitive)',
      () async {
        final repository = MockAuthRepository(
          persistentSessionStorage: InMemoryKeyValueStore(),
        );
        final first = _validProfile();
        await repository.registerWithEmail(
          email: first.email,
          password: first.password,
          profile: first,
        );

        final second = _validProfile(
          username: 'anotherusername',
          email: '  Mustafa@Example.com  ',
        );

        try {
          await repository.registerWithEmail(
            email: second.email,
            password: second.password,
            profile: second,
          );
          fail('expected AuthRepositoryException');
        } on AuthRepositoryException catch (e) {
          final failure = e.failure;
          expect(failure, isA<ConflictFailure>());
          expect((failure as ConflictFailure).field, 'email');
        }
      },
    );

    test('registers successfully with no date of birth collected', () async {
      final repository = MockAuthRepository(
        persistentSessionStorage: InMemoryKeyValueStore(),
      );
      final result = await repository.registerWithEmail(
        email: 'nodob@example.com',
        password: 'correct-horse',
        profile: _validProfile(
          username: 'nodobuser',
          email: 'nodob@example.com',
        ),
      );

      final user = (result.session as AuthenticatedSession).user;
      expect(user.dateOfBirth, isNull);
    });

    test('rejects mismatched password confirmation', () async {
      final repository = MockAuthRepository(
        persistentSessionStorage: InMemoryKeyValueStore(),
      );
      final profile = RegistrationProfile(
        email: 'mismatch@example.com',
        password: 'correct-horse',
        passwordConfirmation: 'different',
        username: 'mismatchuser',
        displayName: 'Mismatch',
        dateOfBirth: DateTime(1995, 5, 20),
        countryCode: CountryCode('TR'),
        acceptedTermsOfService: true,
        acknowledgedPrivacyPolicy: true,
        marketingConsent: MarketingConsent.allow,
      );

      expect(
        () => repository.registerWithEmail(
          email: profile.email,
          password: profile.password,
          profile: profile,
        ),
        throwsA(isA<AuthRepositoryException>()),
      );
    });

    test(
      'rejects registration without accepting the terms of service',
      () async {
        final repository = MockAuthRepository(
          persistentSessionStorage: InMemoryKeyValueStore(),
        );
        final profile = RegistrationProfile(
          email: 'noterms@example.com',
          password: 'correct-horse',
          passwordConfirmation: 'correct-horse',
          username: 'notermsuser',
          displayName: 'No Terms',
          dateOfBirth: DateTime(1995, 5, 20),
          countryCode: CountryCode('TR'),
          acceptedTermsOfService: false,
          acknowledgedPrivacyPolicy: true,
          marketingConsent: MarketingConsent.allow,
        );

        expect(
          () => repository.registerWithEmail(
            email: profile.email,
            password: profile.password,
            profile: profile,
          ),
          throwsA(isA<AuthRepositoryException>()),
        );
      },
    );
  });

  group('signInWithIdentifier', () {
    late MockAuthRepository repository;

    setUp(() async {
      repository = MockAuthRepository(
        persistentSessionStorage: InMemoryKeyValueStore(),
      );
      final profile = _validProfile();
      await repository.registerWithEmail(
        email: profile.email,
        password: profile.password,
        profile: profile,
      );
      await repository.signOut();
    });

    test('signs in with an email identifier', () async {
      final result = await repository.signInWithIdentifier(
        identifier: 'mustafa@example.com',
        password: 'correct-horse',
      );
      expect(result.session, isA<AuthenticatedSession>());
    });

    test('signs in with a username identifier', () async {
      final result = await repository.signInWithIdentifier(
        identifier: 'mustafa.boyama',
        password: 'correct-horse',
      );
      expect(result.session, isA<AuthenticatedSession>());
    });

    test('username identifier is case-insensitive', () async {
      final result = await repository.signInWithIdentifier(
        identifier: 'MUSTAFA.BOYAMA',
        password: 'correct-horse',
      );
      expect(result.session, isA<AuthenticatedSession>());
    });

    test('rejects an incorrect password', () async {
      expect(
        () => repository.signInWithIdentifier(
          identifier: 'mustafa.boyama',
          password: 'wrong',
        ),
        throwsA(isA<AuthRepositoryException>()),
      );
    });

    test('rejects an unknown identifier', () async {
      expect(
        () => repository.signInWithIdentifier(
          identifier: 'nobody',
          password: 'whatever',
        ),
        throwsA(isA<AuthRepositoryException>()),
      );
    });
  });

  group('remember me / secure session persistence', () {
    test('rememberMe: true survives a fresh repository instance sharing the '
        'same persistent storage (simulates an app restart)', () async {
      final secureStore = InMemoryKeyValueStore();
      final first = MockAuthRepository(persistentSessionStorage: secureStore);
      final profile = _validProfile();
      await first.registerWithEmail(
        email: profile.email,
        password: profile.password,
        profile: profile,
      );
      await first.signOut();
      await first.signInWithIdentifier(
        identifier: profile.username,
        password: profile.password,
        rememberMe: true,
      );

      final second = MockAuthRepository(persistentSessionStorage: secureStore);
      final restored = await second.observeSession().first;
      expect(restored, isA<AuthenticatedSession>());
      expect(
        (restored as AuthenticatedSession).user.username,
        profile.username,
      );
    });

    test('rememberMe: false does NOT survive a fresh repository instance even '
        'with the same persistent storage (a real restart gets a fresh '
        'transient/in-memory store, exactly like this test\'s second '
        'instance)', () async {
      final secureStore = InMemoryKeyValueStore();
      final first = MockAuthRepository(persistentSessionStorage: secureStore);
      final profile = _validProfile();
      await first.registerWithEmail(
        email: profile.email,
        password: profile.password,
        profile: profile,
      );
      await first.signOut();
      await first.signInWithIdentifier(
        identifier: profile.username,
        password: profile.password,
        rememberMe: false,
      );
      expect(await first.hasRememberedSession(), isFalse);

      final second = MockAuthRepository(persistentSessionStorage: secureStore);
      final restored = await second.observeSession().first;
      expect(restored, isA<UnauthenticatedSession>());
    });

    test('signing in with rememberMe: false clears a previously remembered '
        'session on the same device', () async {
      final secureStore = InMemoryKeyValueStore();
      final repository = MockAuthRepository(
        persistentSessionStorage: secureStore,
      );
      final profile = _validProfile();
      await repository.registerWithEmail(
        email: profile.email,
        password: profile.password,
        profile: profile,
      );
      expect(await repository.hasRememberedSession(), isTrue);

      await repository.signOut();
      await repository.signInWithIdentifier(
        identifier: profile.username,
        password: profile.password,
        rememberMe: false,
      );

      expect(await repository.hasRememberedSession(), isFalse);
    });

    test(
      'signOut clears both the remembered session and the biometric flag',
      () async {
        final secureStore = InMemoryKeyValueStore();
        final repository = MockAuthRepository(
          persistentSessionStorage: secureStore,
        );
        final profile = _validProfile();
        await repository.registerWithEmail(
          email: profile.email,
          password: profile.password,
          profile: profile,
        );
        await repository.setBiometricLoginEnabled(true);
        expect(await repository.isBiometricLoginEnabled(), isTrue);

        await repository.signOut();

        expect(await repository.hasRememberedSession(), isFalse);
        expect(await repository.isBiometricLoginEnabled(), isFalse);
        expect(await secureStore.read('auth_domain.secure_session.v1'), isNull);
        expect(
          await secureStore.read('auth_domain.biometric_enabled.v1'),
          isNull,
        );
      },
    );

    test(
      'an expired remembered session is treated as unauthenticated',
      () async {
        final secureStore = InMemoryKeyValueStore();
        // A session envelope already past its expiry, written directly to
        // simulate time having passed (rather than waiting 30 real days).
        await secureStore.write(
          'auth_domain.secure_session.v1',
          '{"type":"authenticated","user":{"internalId":"x","playerId":'
              '"1234567890","username":"old","displayName":"Old","email":'
              '"old@example.com","emailVerified":false,"countryCode":"TR",'
              '"preferredLocale":"en","marketingConsent":"deny","createdAt":'
              '"2020-01-01T00:00:00.000","isTestAccount":false},'
              '"requiresProfileCompletion":false,"sessionToken":"tok",'
              '"expiresAt":"2020-01-02T00:00:00.000"}',
        );

        final repository = MockAuthRepository(
          persistentSessionStorage: secureStore,
        );
        final restored = await repository.observeSession().first;

        expect(restored, isA<UnauthenticatedSession>());
        expect(await repository.hasRememberedSession(), isFalse);
      },
    );
  });

  group('biometric sign-in', () {
    test(
      'enabling biometrics requires an existing remembered session',
      () async {
        final repository = MockAuthRepository(
          persistentSessionStorage: InMemoryKeyValueStore(),
        );
        expect(
          () => repository.setBiometricLoginEnabled(true),
          throwsA(isA<AuthRepositoryException>()),
        );
      },
    );

    test(
      'signInWithBiometrics restores the remembered session once enabled',
      () async {
        final secureStore = InMemoryKeyValueStore();
        final repository = MockAuthRepository(
          persistentSessionStorage: secureStore,
        );
        final profile = _validProfile();
        await repository.registerWithEmail(
          email: profile.email,
          password: profile.password,
          profile: profile,
        );
        await repository.setBiometricLoginEnabled(true);

        final result = await repository.signInWithBiometrics();

        expect(result.session, isA<AuthenticatedSession>());
        expect(
          (result.session as AuthenticatedSession).user.username,
          profile.username,
        );
      },
    );

    test(
      'signInWithBiometrics throws when biometrics were never enabled',
      () async {
        final repository = MockAuthRepository(
          persistentSessionStorage: InMemoryKeyValueStore(),
        );
        final profile = _validProfile();
        await repository.registerWithEmail(
          email: profile.email,
          password: profile.password,
          profile: profile,
        );

        expect(
          () => repository.signInWithBiometrics(),
          throwsA(isA<AuthRepositoryException>()),
        );
      },
    );

    test('isBiometricLoginEnabled self-heals to false once the remembered '
        'session it depended on is gone', () async {
      final secureStore = InMemoryKeyValueStore();
      final repository = MockAuthRepository(
        persistentSessionStorage: secureStore,
      );
      final profile = _validProfile();
      await repository.registerWithEmail(
        email: profile.email,
        password: profile.password,
        profile: profile,
      );
      await repository.setBiometricLoginEnabled(true);

      await secureStore.delete('auth_domain.secure_session.v1');

      expect(await repository.isBiometricLoginEnabled(), isFalse);
    });
  });

  group('social sign-in configuration gate', () {
    test(
      'signInWithGoogle throws a ConfigurationFailure when no client ID '
      'is configured for this build (never fakes a successful session)',
      () async {
        final repository = MockAuthRepository(
          persistentSessionStorage: InMemoryKeyValueStore(),
        );

        try {
          await repository.signInWithGoogle();
          fail('expected AuthRepositoryException');
        } on AuthRepositoryException catch (e) {
          expect(e.failure, isA<ConfigurationFailure>());
        }
      },
    );

    test('signInWithApple throws a ConfigurationFailure when no service ID '
        'is configured for this build', () async {
      final repository = MockAuthRepository(
        persistentSessionStorage: InMemoryKeyValueStore(),
      );

      try {
        await repository.signInWithApple();
        fail('expected AuthRepositoryException');
      } on AuthRepositoryException catch (e) {
        expect(e.failure, isA<ConfigurationFailure>());
      }
    });

    test(
      'requires profile completion on first sign-in once configured',
      () async {
        final repository = MockAuthRepository(
          persistentSessionStorage: InMemoryKeyValueStore(),
          googleSignInConfigured: true,
        );
        final result = await repository.signInWithGoogle();
        final session = result.session as AuthenticatedSession;
        expect(session.requiresProfileCompletion, isTrue);
      },
    );
  });

  group('continueAsGuest', () {
    test('produces a guest session', () async {
      final repository = MockAuthRepository(
        persistentSessionStorage: InMemoryKeyValueStore(),
      );
      final result = await repository.continueAsGuest();
      expect(result.session, isA<GuestSession>());
    });

    test(
      'does not clear a dormant remembered session on the same device',
      () async {
        final secureStore = InMemoryKeyValueStore();
        final repository = MockAuthRepository(
          persistentSessionStorage: secureStore,
        );
        final profile = _validProfile();
        await repository.registerWithEmail(
          email: profile.email,
          password: profile.password,
          profile: profile,
        );
        expect(await repository.hasRememberedSession(), isTrue);

        await repository.continueAsGuest();

        expect(await repository.hasRememberedSession(), isTrue);
      },
    );
  });

  group('session persistence', () {
    test('a guest session does not survive a fresh repository instance — '
        'only a remembered (secure-store) session does', () async {
      final storage = InMemoryKeyValueStore();
      final first = MockAuthRepository(persistentSessionStorage: storage);
      await first.continueAsGuest();

      final second = MockAuthRepository(persistentSessionStorage: storage);
      final restored = await second.observeSession().first;
      expect(restored, isA<UnauthenticatedSession>());
    });

    test(
      'signing out clears the persisted session for the next instance',
      () async {
        final storage = InMemoryKeyValueStore();
        final first = MockAuthRepository(persistentSessionStorage: storage);
        final profile = _validProfile();
        await first.registerWithEmail(
          email: profile.email,
          password: profile.password,
          profile: profile,
        );
        await first.signOut();

        final second = MockAuthRepository(persistentSessionStorage: storage);
        final restored = await second.observeSession().first;
        expect(restored, isA<UnauthenticatedSession>());
      },
    );
  });

  group('isUsernameAvailable', () {
    test('is true for a well-formed, unused username', () async {
      final repository = MockAuthRepository(
        persistentSessionStorage: InMemoryKeyValueStore(),
      );
      expect(await repository.isUsernameAvailable('freshuser'), isTrue);
    });

    test('is false once the username is registered', () async {
      final repository = MockAuthRepository(
        persistentSessionStorage: InMemoryKeyValueStore(),
      );
      final profile = _validProfile();
      await repository.registerWithEmail(
        email: profile.email,
        password: profile.password,
        profile: profile,
      );

      expect(await repository.isUsernameAvailable('mustafa.boyama'), isFalse);
    });

    test('is case-insensitive', () async {
      final repository = MockAuthRepository(
        persistentSessionStorage: InMemoryKeyValueStore(),
      );
      final profile = _validProfile();
      await repository.registerWithEmail(
        email: profile.email,
        password: profile.password,
        profile: profile,
      );

      expect(await repository.isUsernameAvailable('MUSTAFA.BOYAMA'), isFalse);
    });

    test('is false for a malformed username (too short)', () async {
      final repository = MockAuthRepository(
        persistentSessionStorage: InMemoryKeyValueStore(),
      );
      expect(await repository.isUsernameAvailable('ab'), isFalse);
    });
  });

  group('observeSession', () {
    test('emits a new event on every session change', () async {
      final repository = MockAuthRepository(
        persistentSessionStorage: InMemoryKeyValueStore(),
      );
      final events = <AuthSession>[];
      final subscription = repository.observeSession().listen(events.add);

      await repository.continueAsGuest();
      await repository.signOut();
      await Future<void>.delayed(Duration.zero);

      expect(events.length, greaterThanOrEqualTo(3));
      await subscription.cancel();
    });
  });
}
