import 'package:flutter/widgets.dart';
import 'package:shared_models/shared_models.dart';

/// One entry in the app's language-selection UI. [isFullyTranslated]
/// distinguishes the two languages with real ARB content (Turkish,
/// English) from the ten prepared-but-not-yet-translated locales — the
/// language popup and settings screen use this to label the rest as
/// "coming soon" rather than silently showing English.
final class SupportedLocale {
  SupportedLocale({
    required this.tag,
    required this.nativeName,
    required this.isFullyTranslated,
  });

  final LocaleTag tag;
  final String nativeName;
  final bool isFullyTranslated;

  Locale toFlutterLocale() {
    final parts = tag.value.split('-');
    if (parts.length == 1) return Locale(parts[0]);
    return Locale.fromSubtags(
      languageCode: parts[0],
      scriptCode: parts[1].length == 4 ? parts[1] : null,
      countryCode: parts[1].length != 4
          ? parts[1]
          : (parts.length > 2 ? parts[2] : null),
    );
  }
}

final class SupportedLocales {
  const SupportedLocales._();

  static final List<SupportedLocale> all = [
    SupportedLocale(
      tag: LocaleTag('tr'),
      nativeName: 'Türkçe',
      isFullyTranslated: true,
    ),
    SupportedLocale(
      tag: LocaleTag('en'),
      nativeName: 'English',
      isFullyTranslated: true,
    ),
    SupportedLocale(
      tag: LocaleTag('es'),
      nativeName: 'Español',
      isFullyTranslated: false,
    ),
    SupportedLocale(
      tag: LocaleTag('es-AR'),
      nativeName: 'Español (Argentina)',
      isFullyTranslated: false,
    ),
    SupportedLocale(
      tag: LocaleTag('pt-BR'),
      nativeName: 'Português (Brasil)',
      isFullyTranslated: false,
    ),
    SupportedLocale(
      tag: LocaleTag('it'),
      nativeName: 'Italiano',
      isFullyTranslated: false,
    ),
    SupportedLocale(
      tag: LocaleTag('fr'),
      nativeName: 'Français',
      isFullyTranslated: false,
    ),
    SupportedLocale(
      tag: LocaleTag('de'),
      nativeName: 'Deutsch',
      isFullyTranslated: false,
    ),
    SupportedLocale(
      tag: LocaleTag('ru'),
      nativeName: 'Русский',
      isFullyTranslated: false,
    ),
    SupportedLocale(
      tag: LocaleTag('hi'),
      nativeName: 'हिन्दी',
      isFullyTranslated: false,
    ),
    SupportedLocale(
      tag: LocaleTag('ja'),
      nativeName: '日本語',
      isFullyTranslated: false,
    ),
    SupportedLocale(
      tag: LocaleTag('zh-Hans'),
      nativeName: '简体中文',
      isFullyTranslated: false,
    ),
  ];

  static final LocaleTag fallback = LocaleTag('en');

  static SupportedLocale? findByTag(String tag) {
    for (final locale in all) {
      if (locale.tag.value.toLowerCase() == tag.toLowerCase()) return locale;
    }
    return null;
  }

  static List<Locale> get flutterLocales =>
      all.map((l) => l.toFlutterLocale()).toList();
}
