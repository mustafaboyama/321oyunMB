import 'package:auth_domain/auth_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/features/auth/presentation/controllers/registration_validators.dart';

void main() {
  const usernameValidator = UsernameValidator();
  const agePolicy = AgePolicy();
  final now = DateTime(2026, 7, 17);

  RegistrationFieldErrors validate({
    String email = 'user@example.com',
    String password = 'correct-horse',
    String passwordConfirmation = 'correct-horse',
    String username = 'validuser',
    String displayName = 'Valid User',
    DateTime? dateOfBirth,
    bool acceptedTermsOfService = true,
    bool acknowledgedPrivacyPolicy = true,
    MarketingConsent? marketingConsent = MarketingConsent.deny,
  }) {
    return validateRegistrationForm(
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
      username: username,
      displayName: displayName,
      dateOfBirth: dateOfBirth ?? DateTime(1995, 5, 20),
      acceptedTermsOfService: acceptedTermsOfService,
      acknowledgedPrivacyPolicy: acknowledgedPrivacyPolicy,
      marketingConsent: marketingConsent,
      usernameValidator: usernameValidator,
      agePolicy: agePolicy,
      now: now,
    );
  }

  test('a fully valid form has no errors', () {
    expect(validate().isValid, isTrue);
  });

  group('email validation', () {
    test('rejects a missing @', () {
      expect(validate(email: 'not-an-email').email, isNotNull);
    });

    test('accepts a normal address', () {
      expect(validate(email: 'a@b.com').email, isNull);
    });
  });

  group('password validation', () {
    test('rejects a password shorter than 8 characters', () {
      expect(
        validate(password: 'short', passwordConfirmation: 'short').password,
        isNotNull,
      );
    });

    test('accepts an 8+ character password', () {
      expect(
        validate(
          password: 'longenough',
          passwordConfirmation: 'longenough',
        ).password,
        isNull,
      );
    });
  });

  group('password confirmation', () {
    test('rejects a mismatch', () {
      expect(
        validate(
          password: 'correct-horse',
          passwordConfirmation: 'different',
        ).passwordConfirmation,
        isNotNull,
      );
    });

    test('accepts a match', () {
      expect(validate().passwordConfirmation, isNull);
    });
  });

  group('username validation', () {
    test('rejects an invalid username', () {
      expect(validate(username: 'a').username, isNotNull);
    });

    test('accepts a valid username', () {
      expect(validate(username: 'mustafa.boyama').username, isNull);
    });
  });

  group('date of birth', () {
    test('is required', () {
      final errors = validateRegistrationForm(
        email: 'a@b.com',
        password: 'correct-horse',
        passwordConfirmation: 'correct-horse',
        username: 'validuser',
        displayName: 'Valid User',
        dateOfBirth: null,
        acceptedTermsOfService: true,
        acknowledgedPrivacyPolicy: true,
        marketingConsent: MarketingConsent.deny,
        usernameValidator: usernameValidator,
        agePolicy: agePolicy,
        now: now,
      );
      expect(errors.dateOfBirth, 'required');
    });

    test('rejects a future date', () {
      expect(validate(dateOfBirth: DateTime(2027)).dateOfBirth, 'invalid');
    });
  });

  group('terms and privacy', () {
    test('requires terms acceptance', () {
      expect(validate(acceptedTermsOfService: false).terms, isNotNull);
    });

    test('requires privacy acknowledgement', () {
      expect(validate(acknowledgedPrivacyPolicy: false).privacy, isNotNull);
    });
  });

  group('marketing consent', () {
    test('requires an explicit choice', () {
      expect(validate(marketingConsent: null).marketing, isNotNull);
    });

    test('registration is valid whether consent is allow or deny', () {
      expect(
        validate(marketingConsent: MarketingConsent.allow).isValid,
        isTrue,
      );
      expect(validate(marketingConsent: MarketingConsent.deny).isValid, isTrue);
    });
  });
}
