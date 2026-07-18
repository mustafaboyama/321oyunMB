import 'package:equatable/equatable.dart';

/// A BCP-47 locale tag (e.g. `en`, `tr`, `es-AR`, `pt-BR`, `zh-Hans`).
/// Deliberately a thin wrapper, not `dart:ui`'s `Locale`, so this package
/// stays Flutter-free; `localization` package converts to/from `Locale`.
final class LocaleTag extends Equatable {
  factory LocaleTag(String value) {
    final normalized = value.trim();
    if (!_pattern.hasMatch(normalized)) {
      throw ArgumentError.value(
        value,
        'value',
        'Must be a valid BCP-47 language tag',
      );
    }
    return LocaleTag._(normalized);
  }

  const LocaleTag._(this.value);

  static final RegExp _pattern = RegExp(r'^[a-zA-Z]{2,3}(-[a-zA-Z0-9]{2,8})*$');

  final String value;

  /// Base language subtag, e.g. `es` for `es-AR`.
  String get languageCode => value.split('-').first;

  @override
  List<Object?> get props => [value];

  @override
  String toString() => value;
}
