import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localization/localization.dart';

void main() {
  const detector = LocaleDetector();

  test('resolves a directly supported language', () {
    expect(detector.resolve(const Locale('tr')).value, 'tr');
    expect(detector.resolve(const Locale('en')).value, 'en');
    expect(detector.resolve(const Locale('fr')).value, 'fr');
  });

  test('resolves es-AR from language+country', () {
    expect(detector.resolve(const Locale('es', 'AR')).value, 'es-AR');
  });

  test('resolves plain es without a region to es, not es-AR', () {
    expect(detector.resolve(const Locale('es')).value, 'es');
  });

  test('resolves pt-BR from language+country', () {
    expect(detector.resolve(const Locale('pt', 'BR')).value, 'pt-BR');
  });

  test('resolves simplified Chinese by default, not Taiwan', () {
    expect(detector.resolve(const Locale('zh')).value, 'zh-Hans');
    expect(detector.resolve(const Locale('zh', 'CN')).value, 'zh-Hans');
    expect(detector.resolve(const Locale('zh', 'TW')).value, 'en');
  });

  test('falls back to English for an unsupported language', () {
    expect(detector.resolve(const Locale('nl')).value, 'en');
  });
}
