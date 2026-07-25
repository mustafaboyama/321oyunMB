import 'package:equatable/equatable.dart';

/// A validated ISO 3166-1 alpha-2 country code (e.g. `TR`, `US`), stored and
/// compared uppercase. Used for registration country, country leaderboards,
/// etc. Deliberately does not carry a display name — that is a localization
/// concern (see `localization` package).
final class CountryCode extends Equatable {
  factory CountryCode(String value) {
    final normalized = value.trim().toUpperCase();
    if (!_pattern.hasMatch(normalized)) {
      throw ArgumentError.value(
        value,
        'value',
        'Must be a 2-letter ISO 3166-1 alpha-2 code',
      );
    }
    return CountryCode._(normalized);
  }

  const CountryCode._(this.value);

  static final RegExp _pattern = RegExp(r'^[A-Z]{2}$');

  final String value;

  static bool isValid(String candidate) =>
      _pattern.hasMatch(candidate.trim().toUpperCase());

  @override
  List<Object?> get props => [value];

  @override
  String toString() => value;
}
