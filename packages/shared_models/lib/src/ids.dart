import 'package:equatable/equatable.dart';

/// Opaque internal identity (e.g. a UUID). Never rendered in UI and never
/// used to derive or validate the public [PlayerId].
final class InternalId extends Equatable {
  const InternalId(this.value);

  final String value;

  @override
  List<Object?> get props => [value];

  @override
  String toString() => value;
}

/// Public-facing 10-digit numeric player identifier
/// (e.g. `PlayerId('5831047296')`). Safe to display in UI.
final class PlayerId extends Equatable {
  factory PlayerId(String value) {
    if (!_pattern.hasMatch(value)) {
      throw ArgumentError.value(
        value,
        'value',
        'Player ID must be exactly 10 digits',
      );
    }
    return PlayerId._(value);
  }

  const PlayerId._(this.value);

  static final RegExp _pattern = RegExp(r'^[0-9]{10}$');

  final String value;

  /// `true` if [candidate] is a syntactically valid 10-digit player ID.
  static bool isValid(String candidate) => _pattern.hasMatch(candidate);

  @override
  List<Object?> get props => [value];

  @override
  String toString() => value;
}
