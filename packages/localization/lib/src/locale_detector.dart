import 'package:flutter/widgets.dart';
import 'package:shared_models/shared_models.dart';

import 'supported_locale.dart';

/// Resolves a device [Locale] to one of [SupportedLocales.all], falling
/// back to English when unsupported (spec §8: "Detect device language and
/// region... Fall back to English when unsupported").
final class LocaleDetector {
  const LocaleDetector();

  LocaleTag resolve(Locale deviceLocale) {
    final languageCode = deviceLocale.languageCode;
    final countryCode = deviceLocale.countryCode;
    final scriptCode = deviceLocale.scriptCode;

    if (languageCode == 'es' && countryCode == 'AR') return LocaleTag('es-AR');
    if (languageCode == 'pt' && countryCode == 'BR') return LocaleTag('pt-BR');
    // Only Simplified Chinese is prepared today; Traditional-leaning
    // regions (Taiwan, Hong Kong, Macau) fall back to English rather than
    // being silently mapped to the wrong script.
    const traditionalLeaningRegions = {'TW', 'HK', 'MO'};
    if (languageCode == 'zh' &&
        scriptCode != 'Hant' &&
        !traditionalLeaningRegions.contains(countryCode)) {
      return LocaleTag('zh-Hans');
    }

    final exact = SupportedLocales.findByTag(languageCode);
    if (exact != null) return exact.tag;

    return SupportedLocales.fallback;
  }
}
