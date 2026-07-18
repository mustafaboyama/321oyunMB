import 'package:shared_models/shared_models.dart';
import 'package:test/test.dart';

void main() {
  group('PlayerId', () {
    test('accepts a valid 10-digit id', () {
      final id = PlayerId('5831047296');
      expect(id.value, '5831047296');
    });

    test('rejects ids that are not exactly 10 digits', () {
      expect(() => PlayerId('123'), throwsArgumentError);
      expect(() => PlayerId('12345678901'), throwsArgumentError);
      expect(() => PlayerId('58310a7296'), throwsArgumentError);
    });

    test('isValid does not throw', () {
      expect(PlayerId.isValid('5831047296'), isTrue);
      expect(PlayerId.isValid('abc'), isFalse);
    });

    test('equality is value-based', () {
      expect(PlayerId('5831047296'), equals(PlayerId('5831047296')));
    });
  });

  group('CountryCode', () {
    test('normalizes to uppercase', () {
      expect(CountryCode('tr').value, 'TR');
    });

    test('rejects invalid codes', () {
      expect(() => CountryCode('TUR'), throwsArgumentError);
      expect(() => CountryCode('1'), throwsArgumentError);
    });
  });

  group('LocaleTag', () {
    test('accepts region and script subtags', () {
      expect(LocaleTag('es-AR').languageCode, 'es');
      expect(LocaleTag('zh-Hans').languageCode, 'zh');
      expect(LocaleTag('tr').languageCode, 'tr');
    });

    test('rejects malformed tags', () {
      expect(() => LocaleTag(''), throwsArgumentError);
    });
  });
}
