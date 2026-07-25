import 'username_filter.dart';

enum UsernameValidationError {
  invalidLength,
  invalidCharacters,
  edgePeriod,
  consecutivePeriods,
  reserved,
}

/// Pure formatting/reserved-word validation for usernames (spec §11).
/// Uniqueness ("taken") is a data-layer concern — it needs a repository
/// lookup — and is deliberately not part of this class.
final class UsernameValidator {
  const UsernameValidator({this.filter = const ReservedUsernameFilter()});

  final UsernameFilter filter;

  static final RegExp _allowedCharacters = RegExp(r'^[a-z0-9._]+$');

  /// Normalizes (trim + lowercase) so uniqueness comparisons are
  /// case-insensitive, per spec §11.
  String normalize(String raw) => raw.trim().toLowerCase();

  /// Returns `null` if [raw] is valid, otherwise the first rule it fails.
  UsernameValidationError? validate(String raw) {
    final normalized = normalize(raw);

    if (normalized.length < 3 || normalized.length > 20) {
      return UsernameValidationError.invalidLength;
    }
    if (!_allowedCharacters.hasMatch(normalized)) {
      return UsernameValidationError.invalidCharacters;
    }
    if (normalized.startsWith('.') || normalized.endsWith('.')) {
      return UsernameValidationError.edgePeriod;
    }
    if (normalized.contains('..')) {
      return UsernameValidationError.consecutivePeriods;
    }
    if (!filter.isAllowed(normalized)) {
      return UsernameValidationError.reserved;
    }
    return null;
  }

  /// Formats a stored/normalized username for display, e.g. `mustafa` ->
  /// `@mustafa` (spec §11: "Display the username with @ in the
  /// interface").
  String toDisplayHandle(String normalizedUsername) => '@$normalizedUsername';
}
