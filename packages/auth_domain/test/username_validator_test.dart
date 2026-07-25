import 'package:auth_domain/auth_domain.dart';
import 'package:test/test.dart';

void main() {
  const validator = UsernameValidator();

  group('normalize', () {
    test('trims and lowercases', () {
      expect(validator.normalize('  Mustafa.Boyama  '), 'mustafa.boyama');
    });
  });

  group('validate', () {
    test('accepts a valid username', () {
      expect(validator.validate('mustafa.boyama'), isNull);
      expect(validator.validate('user_123'), isNull);
    });

    test('rejects usernames shorter than 3 characters', () {
      expect(validator.validate('ab'), UsernameValidationError.invalidLength);
    });

    test('rejects usernames longer than 20 characters', () {
      expect(
        validator.validate('a' * 21),
        UsernameValidationError.invalidLength,
      );
    });

    test('rejects disallowed characters', () {
      expect(
        validator.validate('mustafa boyama'),
        UsernameValidationError.invalidCharacters,
      );
      expect(
        validator.validate('mustafa@boyama'),
        UsernameValidationError.invalidCharacters,
      );
      expect(
        validator.validate('mustafa-boyama'),
        UsernameValidationError.invalidCharacters,
      );
    });

    test('rejects a leading period', () {
      expect(
        validator.validate('.mustafa'),
        UsernameValidationError.edgePeriod,
      );
    });

    test('rejects a trailing period', () {
      expect(
        validator.validate('mustafa.'),
        UsernameValidationError.edgePeriod,
      );
    });

    test('rejects consecutive periods', () {
      expect(
        validator.validate('mustafa..boyama'),
        UsernameValidationError.consecutivePeriods,
      );
    });

    test('rejects reserved usernames', () {
      expect(validator.validate('admin'), UsernameValidationError.reserved);
      expect(validator.validate('ADMIN'), UsernameValidationError.reserved);
    });

    test('validation is normalization-aware (case-insensitive)', () {
      expect(validator.validate('MUSTAFA'), isNull);
    });
  });

  group('toDisplayHandle', () {
    test('prefixes with @', () {
      expect(validator.toDisplayHandle('mustafaboyama'), '@mustafaboyama');
    });
  });
}
