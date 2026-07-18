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
    dateOfBirth: DateTime(1995, 5, 20),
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
        sessionStorage: InMemoryKeyValueStore(),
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
          sessionStorage: InMemoryKeyValueStore(),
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
        sessionStorage: InMemoryKeyValueStore(),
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

      expect(
        () => repository.registerWithEmail(
          email: second.email,
          password: second.password,
          profile: second,
        ),
        throwsA(isA<AuthRepositoryException>()),
      );
    });

    test('rejects mismatched password confirmation', () async {
      final repository = MockAuthRepository(
        sessionStorage: InMemoryKeyValueStore(),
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
          sessionStorage: InMemoryKeyValueStore(),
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
      repository = MockAuthRepository(sessionStorage: InMemoryKeyValueStore());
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

  group('continueAsGuest', () {
    test('produces a guest session', () async {
      final repository = MockAuthRepository(
        sessionStorage: InMemoryKeyValueStore(),
      );
      final result = await repository.continueAsGuest();
      expect(result.session, isA<GuestSession>());
    });
  });

  group('social sign-in', () {
    test('requires profile completion on first sign-in', () async {
      final repository = MockAuthRepository(
        sessionStorage: InMemoryKeyValueStore(),
      );
      final result = await repository.signInWithGoogle();
      final session = result.session as AuthenticatedSession;
      expect(session.requiresProfileCompletion, isTrue);
    });
  });

  group('session persistence', () {
    test(
      'a new repository instance restores a persisted guest session',
      () async {
        final storage = InMemoryKeyValueStore();
        final first = MockAuthRepository(sessionStorage: storage);
        await first.continueAsGuest();

        final second = MockAuthRepository(sessionStorage: storage);
        final restored = await second.observeSession().first;
        expect(restored, isA<GuestSession>());
      },
    );

    test(
      'a new repository instance restores a persisted authenticated session',
      () async {
        final storage = InMemoryKeyValueStore();
        final first = MockAuthRepository(sessionStorage: storage);
        final profile = _validProfile();
        await first.registerWithEmail(
          email: profile.email,
          password: profile.password,
          profile: profile,
        );

        final second = MockAuthRepository(sessionStorage: storage);
        final restored = await second.observeSession().first;
        expect(restored, isA<AuthenticatedSession>());
        expect(
          (restored as AuthenticatedSession).user.username,
          'mustafa.boyama',
        );
      },
    );

    test(
      'signing out clears the persisted session for the next instance',
      () async {
        final storage = InMemoryKeyValueStore();
        final first = MockAuthRepository(sessionStorage: storage);
        await first.continueAsGuest();
        await first.signOut();

        final second = MockAuthRepository(sessionStorage: storage);
        final restored = await second.observeSession().first;
        expect(restored, isA<UnauthenticatedSession>());
      },
    );
  });

  group('observeSession', () {
    test('emits a new event on every session change', () async {
      final repository = MockAuthRepository(
        sessionStorage: InMemoryKeyValueStore(),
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
