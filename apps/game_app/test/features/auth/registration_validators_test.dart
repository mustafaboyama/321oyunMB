import 'package:auth_domain/auth_domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/features/auth/presentation/controllers/registration_validators.dart';

void main() {
  const usernameValidator = UsernameValidator();

  RegistrationFieldErrors validate({
    String email = 'user@example.com',
    String password = 'correct-horse',
    String passwordConfirmation = 'correct-horse',
    String username = 'validuser',
    String displayName = 'Valid User',
    bool acceptedTermsOfService = true,
    bool acknowledgedPrivacyPolicy = true,
  }) {
    return validateRegistrationForm(
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
      username: username,
      displayName: displayName,
      acceptedTermsOfService: acceptedTermsOfService,
      acknowledgedPrivacyPolicy: acknowledgedPrivacyPolicy,
      usernameValidator: usernameValidator,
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

  group('terms and privacy', () {
    test('requires terms acceptance', () {
      expect(validate(acceptedTermsOfService: false).terms, isNotNull);
    });

    test('requires privacy acknowledgement', () {
      expect(validate(acknowledgedPrivacyPolicy: false).privacy, isNotNull);
    });
  });

  test('registration has no date-of-birth or marketing-consent field — '
      'neither is required (spec: DOB removed from the form; marketing '
      'consent is optional)', () {
    // If either were still required, this fully-filled-out-otherwise
    // form would be invalid. Asserting isValid here is the regression
    // guard for both removals at once.
    expect(validate().isValid, isTrue);
  });
}
