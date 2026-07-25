import 'dart:ui';

/// A small reference list of country codes + English names for the
/// registration country picker. Not a domain package — country names are
/// reference/proper-noun data (similar precedent to team names in
/// `football_data`'s seed data), not app UI chrome text, so it does not
/// need to go through ARB localization. Prepared for country-based
/// leaderboards (spec §14) via [CountryOption.code].
final class CountryOption {
  const CountryOption({required this.code, required this.englishName});

  final String code;
  final String englishName;
}

const List<CountryOption> countryCatalog = [
  CountryOption(code: 'TR', englishName: 'Türkiye'),
  CountryOption(code: 'US', englishName: 'United States'),
  CountryOption(code: 'GB', englishName: 'United Kingdom'),
  CountryOption(code: 'DE', englishName: 'Germany'),
  CountryOption(code: 'FR', englishName: 'France'),
  CountryOption(code: 'ES', englishName: 'Spain'),
  CountryOption(code: 'IT', englishName: 'Italy'),
  CountryOption(code: 'PT', englishName: 'Portugal'),
  CountryOption(code: 'NL', englishName: 'Netherlands'),
  CountryOption(code: 'BR', englishName: 'Brazil'),
  CountryOption(code: 'AR', englishName: 'Argentina'),
  CountryOption(code: 'MX', englishName: 'Mexico'),
  CountryOption(code: 'RU', englishName: 'Russia'),
  CountryOption(code: 'JP', englishName: 'Japan'),
  CountryOption(code: 'CN', englishName: 'China'),
  CountryOption(code: 'IN', englishName: 'India'),
  CountryOption(code: 'SE', englishName: 'Sweden'),
  CountryOption(code: 'NG', englishName: 'Nigeria'),
  CountryOption(code: 'EG', englishName: 'Egypt'),
  CountryOption(code: 'AU', englishName: 'Australia'),
];

CountryOption findCountryOption(String code) => countryCatalog.firstWhere(
  (c) => c.code == code,
  orElse: () => countryCatalog.first,
);

/// Preselects the registration country field from the device region (spec
/// §14: "Detect from device region. Preselect the detected country.") —
/// deliberately the coarse locale region, not precise device location.
/// Falls back to the first catalog entry when the device region isn't in
/// [countryCatalog].
String detectDefaultCountryCode(Locale deviceLocale) {
  final regionCode = deviceLocale.countryCode;
  if (regionCode == null) return countryCatalog.first.code;
  final match = countryCatalog.where((c) => c.code == regionCode);
  return match.isEmpty ? countryCatalog.first.code : match.first.code;
}
